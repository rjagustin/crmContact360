import { LightningElement, api, track, wire } from 'lwc';
import { refreshApex } from '@salesforce/apex';
import getSegments from '@salesforce/apex/UnifiedProfileController.getSegments';

// Paleta de colores rotativa para los segmentos
const COLOR_PALETTE = [
    { badgeClass: 'seg-badge seg-gold',   dotClass: 'seg-dot dot-gold',   cardClass: 'segment-card card-gold',   icon: 'utility:ribbon'      },
    { badgeClass: 'seg-badge seg-green',  dotClass: 'seg-dot dot-green',  cardClass: 'segment-card card-green',  icon: 'utility:cart'        },
    { badgeClass: 'seg-badge seg-blue',   dotClass: 'seg-dot dot-blue',   cardClass: 'segment-card card-blue',   icon: 'utility:notification'},
    { badgeClass: 'seg-badge seg-purple', dotClass: 'seg-dot dot-purple', cardClass: 'segment-card card-purple', icon: 'utility:like'        },
    { badgeClass: 'seg-badge seg-orange', dotClass: 'seg-dot dot-orange', cardClass: 'segment-card card-orange', icon: 'utility:lightning'   },
    { badgeClass: 'seg-badge seg-gray',   dotClass: 'seg-dot dot-gray',   cardClass: 'segment-card card-gray',   icon: 'utility:settings'   }
];

export default class UnifiedProfileSegments extends LightningElement {
    @api recordId;

    @track isLoading = true;
    @track errorMessage = null;
    @track segments = [];

    _wiredResult;

    @wire(getSegments, { individualId: '$recordId' })
    wiredSegments(result) {
        this._wiredResult = result;
        const { data, error } = result;
        this.isLoading = false;
        if (data) {
            this.errorMessage = null;
            this.segments     = data.map((s, idx) => ({
                ...s,
                ...COLOR_PALETTE[idx % COLOR_PALETTE.length]
            }));
        } else if (error) {
            this.errorMessage = error?.body?.message || 'Error al cargar segmentos.';
        }
    }

    get segmentCount() { return this.segments.length; }
    get hasError()     { return !!this.errorMessage; }
    get isEmpty()      { return !this.isLoading && !this.hasError && this.segments.length === 0; }

    handleRefresh() {
        this.isLoading = true;
        refreshApex(this._wiredResult);
    }
}