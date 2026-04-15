import { LightningElement, api, wire, track } from 'lwc';
import { CurrentPageReference } from 'lightning/navigation';
import { refreshApex } from '@salesforce/apex';
import getDCProfile from '@salesforce/apex/UnifiedProfileController.getDCProfile';

// ── Mock para datos que no vienen del Apex ───────────────────────────────────
const MOCK_PROFILE_EXTRA = {
    title        : 'Senior Marketing Manager',
    company      : 'Acme Corporation',
    campaign     : 'Spring Promo 2026',
    segment      : 'High-Value Loyalists',
    ltv          : '$14,320',
    propensity   : '78%',
    engagementScore: 84,
};

export default class DcProfileSidebar extends LightningElement {

    /** Se puede pasar directo desde la FlexiPage */
    @api profileId;

    @track _resolvedId = null;
    @track _profile    = null;
    @track error       = null;
    _wiredResult;

    // ── Leer c__id desde la URL si no viene como @api ─────────────────────

    @wire(CurrentPageReference)
    handlePageRef(pageRef) {
        const urlId = pageRef?.state?.c__id;
        if (urlId && urlId !== this._resolvedId) {
            this._resolvedId = urlId;
        } else if (this.profileId && this.profileId !== this._resolvedId) {
            this._resolvedId = this.profileId;
        }
    }

    // ── Wire principal ────────────────────────────────────────────────────

    @wire(getDCProfile, {
        profileId  : '$_resolvedId',
        objectName : 'UnifiedIndividual__dlm'
    })
    wiredProfile(result) {
        this._wiredResult = result;
        const { data, error } = result;
        if (data) {
            this.error    = data.error || null;
            this._profile = data.error ? null : this._enrich(data);
        } else if (error) {
            this.error    = error?.body?.message || 'Error al cargar el perfil.';
            this._profile = null;
        }
    }

    // ── Enriquecer datos ──────────────────────────────────────────────────

    _enrich(data) {
        const fields = data.fields || [];

        const get = (apiName) =>
            fields.find(f => f.apiName === apiName)?.value || '';

        const firstName = get('ssot__FirstName__c');
        const lastName  = get('ssot__LastName__c');
        const fullName  = get('ssot__PersonName__c')
                        || `${firstName} ${lastName}`.trim()
                        || data.profileId;
        const initials  = ((firstName[0] || '') + (lastName[0] || '')).toUpperCase() || '?';

        // Buscar email y teléfono en los campos del apex
        const emailField = fields.find(f =>
            f.apiName?.toLowerCase().includes('email') ||
            f.label?.toLowerCase().includes('email') ||
            f.type === 'email'
        );
        const phoneField = fields.find(f =>
            f.apiName?.toLowerCase().includes('phone') ||
            f.apiName?.toLowerCase().includes('tel') ||
            f.label?.toLowerCase().includes('phone') ||
            f.label?.toLowerCase().includes('telefono') ||
            f.type === 'phone'
        );

        return {
            profileId      : data.profileId,
            initials,
            fullName,
            firstName,
            lastName,
            // Info principal — apex o mock
            customerId  : data.profileId || '—',
            email       : (emailField?.value && emailField.value !== 'null')
                            ? emailField.value : 'john.doe@example.com',
            phone       : (phoneField?.value && phoneField.value !== 'null')
                            ? phoneField.value : '+1 (555) 234-5678',
            // 100% mock
            title       : MOCK_PROFILE_EXTRA.title,
            company     : MOCK_PROFILE_EXTRA.company,
            location    : 'Buenos Aires, Argentina',
            campaign    : MOCK_PROFILE_EXTRA.campaign,
            segment     : MOCK_PROFILE_EXTRA.segment,
            ltv         : MOCK_PROFILE_EXTRA.ltv,
            propensity      : MOCK_PROFILE_EXTRA.propensity,
            propensityNum   : parseInt(MOCK_PROFILE_EXTRA.propensity, 10),
            propensityStyle : `width:${parseInt(MOCK_PROFILE_EXTRA.propensity, 10)}%`,
            propensityClass : `prop-bar-fill ${
                parseInt(MOCK_PROFILE_EXTRA.propensity, 10) >= 70 ? 'eng-high' :
                parseInt(MOCK_PROFILE_EXTRA.propensity, 10) >= 40 ? 'eng-mid'  : 'eng-low'
            }`,
            engScore    : MOCK_PROFILE_EXTRA.engagementScore,
            engScoreStyle: `width:${MOCK_PROFILE_EXTRA.engagementScore}%`,
            engScoreClass: `eng-bar-fill ${
                MOCK_PROFILE_EXTRA.engagementScore >= 70 ? 'eng-high' :
                MOCK_PROFILE_EXTRA.engagementScore >= 40 ? 'eng-mid'  : 'eng-low'
            }`,
        };
    }

    // ── Getters ───────────────────────────────────────────────────────────

    get isLoading()     { return !!this._resolvedId && !this._profile && !this.error; }
    get hasProfile()    { return !!this._profile; }
    get hasError()      { return !!this.error; }
    get isEmpty()       { return !this._resolvedId; }
    get _skeletonRows() { return [1, 2, 3, 4, 5, 6]; }

    get profile()    { return this._profile; }

    get shortId() {
        const id = this._resolvedId || '';
        return id.length > 18 ? id.substring(0, 8) + '…' : id;
    }

    handleRefresh() {
        this._profile = null;
        this.error    = null;
        if (this._wiredResult) refreshApex(this._wiredResult);
    }
}
