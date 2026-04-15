import { LightningElement, api, wire, track } from 'lwc';
import { refreshApex } from '@salesforce/apex';
import getDCProfile from '@salesforce/apex/UnifiedProfileController.getDCProfile';

export default class UnifiedProfileDCData extends LightningElement {
    @api objectName = 'UnifiedssotIndividualCid__dlm';

    @track _profile  = null;
    @track error     = null;

    _profileId;
    _wiredResult;

    @api
    get profileId() {
        return this._profileId;
    }
    set profileId(val) {
        this._profileId = val;
    }

    @wire(getDCProfile, { profileId: '$_profileId', objectName: '$objectName' })
    wiredProfile(result) {
        this._wiredResult = result;
        const { data, error } = result;
        if (data) {
            if (data.error) {
                this.error    = data.error;
                this._profile = null;
            } else {
                this.error    = null;
                this._profile = this._enrichProfile(data);
            }
        } else if (error) {
            this.error    = error?.body?.message || error?.message || 'Error al obtener datos del perfil unificado.';
            this._profile = null;
        }
    }

    get isLoading() {
        return this._profileId && !this._profile && !this.error;
    }
    get profile() {
        return this._profile;
    }

    _enrichProfile(data) {
        // Agregar índice y clases a los campos
        const fields = (data.fields || [])
            .filter(f => f.label && f.value)
            .map((f, idx) => ({
                ...f,
                key:        idx,
                isEmail:    f.type === 'email',
                isPhone:    f.type === 'phone',
                isCurrency: f.type === 'currency',
                isBoolean:  f.type === 'boolean',
                isDatetime: f.type === 'datetime',
                isDate:     f.type === 'date',
                isId:       f.type === 'id',
                isText:     !['email','phone','currency','boolean','datetime','date','id'].includes(f.type),
                boolValue:  f.value === 'true',
                chipClass:  f.type === 'id' ? 'field-chip field-chip-id' : 'field-chip'
            }));

        const relatedObjects = (data.relatedObjects || []).map((rel, rIdx) => ({
            ...rel,
            key:      rIdx,
            isOpen:   true,
            iconName: this._iconForObject(rel.objectName),
            records:  (rel.records || []).map((rec, recIdx) => ({
                key:    recIdx,
                fields: (rec || [])
                    .filter(f => f.label && f.value)
                    .map((f, fIdx) => ({
                        ...f,
                        key:        fIdx,
                        isEmail:    f.type === 'email',
                        isPhone:    f.type === 'phone',
                        isCurrency: f.type === 'currency',
                        isBoolean:  f.type === 'boolean',
                        isDatetime: f.type === 'datetime' || f.type === 'date',
                        isId:       f.type === 'id',
                        isText:     !['email','phone','currency','boolean','datetime','date','id'].includes(f.type),
                        boolValue:  f.value === 'true'
                    }))
            }))
        }));

        return { ...data, fields, relatedObjects };
    }

    _iconForObject(objName) {
        if (!objName) return 'standard:record';
        const n = objName.toLowerCase();
        if (n.includes('email'))   return 'standard:email';
        if (n.includes('phone'))   return 'standard:contact';
        if (n.includes('address')) return 'standard:address';
        if (n.includes('order') || n.includes('sales')) return 'standard:orders';
        if (n.includes('case'))    return 'standard:case';
        if (n.includes('individual') || n.includes('profile')) return 'standard:person_account';
        return 'standard:record';
    }

    get hasProfile()    { return !!this.profile; }
    get hasFields()     { return this.profile?.fields?.length > 0; }
    get hasRelated()    { return this.profile?.relatedObjects?.length > 0; }
    get hasError()      { return !!this.error; }
    get fromDataCloud() { return this.profile?.fromDataCloud === true; }

    get sourceBadgeClass() {
        return this.fromDataCloud
            ? 'source-badge source-badge-dc'
            : 'source-badge source-badge-crm';
    }
    get sourceBadgeLabel() {
        return this.fromDataCloud ? '⚡ Data Cloud' : '🔗 CRM Fallback';
    }

    get idLabel() {
        return this.profile?.profileId
            ? this.profile.profileId.substring(0, 8) + '…'
            : '';
    }

    handleToggleSection(event) {
        const idx = event.currentTarget.dataset.idx;
        const rel = this.profile.relatedObjects[idx];
        // Clonamos para forzar reactivity
        const updated = this.profile.relatedObjects.map((r, i) =>
            i === parseInt(idx, 10) ? { ...r, isOpen: !r.isOpen } : r
        );
        this.profile = { ...this.profile, relatedObjects: updated };
    }

    handleRefresh() {
        this._profile = null;
        this.error    = null;
        if (this._wiredResult) {
            refreshApex(this._wiredResult);
        }
    }
}