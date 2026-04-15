import { LightningElement, api, track, wire } from 'lwc';
import { CurrentPageReference } from 'lightning/navigation';

export default class UnifiedProfilePage extends LightningElement {
    @api recordId;
    @api pageTitle    = 'Perfil Unificado del Cliente';
    @api pageSubtitle = 'Vista 360° impulsada por Salesforce Data Cloud';

    @track _resolvedId;
    @track _objectName = 'UnifiedssotIndividualCid__dlm';

    // Lee c__id y c__objectName del URL (Profile Explorer de Data Cloud)
    @wire(CurrentPageReference)
    setPageRef(pageRef) {
        if (pageRef) {
            const cId  = pageRef.state?.c__id;
            const cObj = pageRef.state?.c__objectName;
            this._resolvedId  = cId  || this.recordId;
            this._objectName  = cObj || 'UnifiedssotIndividualCid__dlm';
        }
    }

    get effectiveRecordId() {
        return this._resolvedId || this.recordId;
    }

    get effectiveObjectName() {
        return this._objectName;
    }

    /**
     * True si el ID es un ID de Data Cloud (no un Salesforce CRM ID).
     * Salesforce CRM IDs: exactamente 15 o 18 chars, solo [A-Za-z0-9].
     * Data Cloud IDs: cualquier otro formato (hex 32/36, alfanum 19, etc.)
     *   ej: "qE7000009765186CAA" (19 chars), "24f6d5832b62c93d76ef3c1468258e43" (32 hex)
     */
    get isDCProfile() {
        const id = this.effectiveRecordId;
        if (!id) return false;
        // Salesforce CRM ID: 15 o 18 chars alfanuméricos estrictos
        const isCRMId = /^[A-Za-z0-9]{15}$/.test(id) || /^[A-Za-z0-9]{18}$/.test(id);
        return !isCRMId;
    }

    get showCRMComponents() {
        return !this.isDCProfile;
    }

    get showDCComponent() {
        return !!this.effectiveRecordId;
    }

    get showHero() {
        // El hero CRM solo tiene sentido con un Salesforce CRM ID
        return !this.isDCProfile && !!this.effectiveRecordId;
    }
}