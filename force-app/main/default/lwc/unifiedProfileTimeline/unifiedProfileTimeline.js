import { LightningElement, api, track, wire } from 'lwc';
import { refreshApex } from '@salesforce/apex';
import getTimeline from '@salesforce/apex/UnifiedProfileController.getTimeline';

// Mapeo de tipo de evento → estilos e iconos visuales
const TYPE_CONFIG = {
    purchase: { icon: 'utility:cart',             iconBg: 'icon-bg-green',  tag: 'Compra',  tagClass: 'tag tag-purchase' },
    email:    { icon: 'utility:email',             iconBg: 'icon-bg-blue',   tag: 'Email',   tagClass: 'tag tag-email'    },
    service:  { icon: 'utility:service_contract',  iconBg: 'icon-bg-yellow', tag: 'Servicio',tagClass: 'tag tag-service'  },
    web:      { icon: 'utility:world',             iconBg: 'icon-bg-purple', tag: 'Web',     tagClass: 'tag tag-web'      },
    loyalty:  { icon: 'utility:ribbon',            iconBg: 'icon-bg-orange', tag: 'Lealtad', tagClass: 'tag tag-loyalty'  },
    push:     { icon: 'utility:notification',      iconBg: 'icon-bg-blue',   tag: 'Mobile',  tagClass: 'tag tag-email'    }
};

export default class UnifiedProfileTimeline extends LightningElement {
    @api recordId;
    @api maxItems = 6;

    @track filter = 'all';
    @track showAll = false;
    @track isLoading = true;
    @track errorMessage = null;
    @track _rawEvents = [];

    _wiredResult;

    filterOptions = [
        { label: 'Todos',    value: 'all'      },
        { label: 'Compras',  value: 'purchase' },
        { label: 'Marketing',value: 'email'    },
        { label: 'Servicio', value: 'service'  },
        { label: 'Web',      value: 'web'      }
    ];

    @wire(getTimeline, { individualId: '$recordId', maxItems: 20 })
    wiredTimeline(result) {
        this._wiredResult = result;
        const { data, error } = result;
        this.isLoading = false;
        if (data) {
            this.errorMessage = null;
            this._rawEvents   = data.map((e, idx) => this._enrichEvent(e, idx));
        } else if (error) {
            this.errorMessage = error?.body?.message || 'Error al cargar el historial.';
        }
    }

    _enrichEvent(e, idx) {
        const cfg = TYPE_CONFIG[e.type] || {
            icon: 'utility:activity', iconBg: 'icon-bg-blue', tag: e.type, tagClass: 'tag tag-email'
        };
        return {
            ...e,
            ...cfg,
            id:            e.id || String(idx),
            formattedDate: this._formatDate(e.eventDate)
        };
    }

    _formatDate(iso) {
        if (!iso) return '';
        const d = new Date(iso);
        return d.toLocaleDateString('es-MX', {
            day: '2-digit', month: 'short', year: 'numeric',
            hour: '2-digit', minute: '2-digit'
        });
    }

    get _filtered() {
        return this.filter === 'all'
            ? this._rawEvents
            : this._rawEvents.filter(e => e.type === this.filter);
    }

    get eventsWithFormattedDate() {
        return this.showAll ? this._filtered : this._filtered.slice(0, this.maxItems);
    }

    get hasMore() {
        return !this.showAll && this._filtered.length > this.maxItems;
    }

    get toggleLabel() {
        return this.showAll ? 'Mostrar menos' : 'Ver todo el historial';
    }

    get hasError()  { return !!this.errorMessage; }
    get isEmpty()   { return !this.isLoading && !this.hasError && this._rawEvents.length === 0; }

    get filterButtonsWithClass() {
        return this.filterOptions.map(opt => ({
            ...opt,
            cssClass: `filter-btn${this.filter === opt.value ? ' filter-btn-active' : ''}`
        }));
    }

    handleFilterChange(event) {
        this.filter  = event.currentTarget.dataset.value;
        this.showAll = false;
    }

    handleToggleAll() {
        this.showAll = !this.showAll;
    }

    handleRefresh() {
        this.isLoading = true;
        refreshApex(this._wiredResult);
    }
}