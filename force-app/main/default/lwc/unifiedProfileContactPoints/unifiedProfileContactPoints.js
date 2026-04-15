import { LightningElement, api, wire, track } from 'lwc';
import { refreshApex } from '@salesforce/apex';
import getContactPoints from '@salesforce/apex/UnifiedProfileController.getContactPoints';

const TYPE_STYLE = {
    'Email':     { icon: 'utility:email',    iconBgClass: 'cp-icon-bg bg-blue'   },
    'Telefono':  { icon: 'utility:call',     iconBgClass: 'cp-icon-bg bg-green'  },
    'Teléfono':  { icon: 'utility:call',     iconBgClass: 'cp-icon-bg bg-green'  },
    'Mobile':    { icon: 'utility:call',     iconBgClass: 'cp-icon-bg bg-green'  },
    'WhatsApp':  { icon: 'utility:chat',     iconBgClass: 'cp-icon-bg bg-teal'   },
    'Direccion': { icon: 'utility:location', iconBgClass: 'cp-icon-bg bg-orange' },
    'Dirección': { icon: 'utility:location', iconBgClass: 'cp-icon-bg bg-orange' }
};

export default class UnifiedProfileContactPoints extends LightningElement {
    @track _contactPoints = [];
    @track errorMessage   = null;

    _recordId;
    _wiredResult;

    @api
    get recordId() {
        return this._recordId;
    }
    set recordId(val) {
        this._recordId = val;
    }

    @wire(getContactPoints, { unifiedId: '$_recordId' })
    wiredCP(result) {
        this._wiredResult = result;
        const { data, error } = result;
        if (data) {
            this.errorMessage  = null;
            this._contactPoints = data.map(cp => ({
                ...cp,
                ...(TYPE_STYLE[cp.type] || { icon: 'utility:identity', iconBgClass: 'cp-icon-bg bg-blue' })
            }));
        } else if (error) {
            this.errorMessage   = error?.body?.message || 'Error al cargar puntos de contacto.';
            this._contactPoints = [];
        }
    }

    get isLoading()     { return this._recordId && !this._contactPoints.length && !this.errorMessage; }
    get contactPoints() { return this._contactPoints; }
    get totalPoints()   { return this._contactPoints.length; }
    get hasError()      { return !!this.errorMessage; }
    get isEmpty()       { return !this.isLoading && !this.hasError && this._contactPoints.length === 0; }

    handleRefresh() {
        this._contactPoints = [];
        this.errorMessage   = null;
        if (this._wiredResult) {
            refreshApex(this._wiredResult);
        }
    }
}