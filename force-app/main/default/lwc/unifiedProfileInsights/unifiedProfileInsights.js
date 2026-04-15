import { LightningElement, api, track, wire } from 'lwc';
import { refreshApex } from '@salesforce/apex';
import getInsights from '@salesforce/apex/UnifiedProfileController.getInsights';

const ICON_MAP = {
    ltv:    { icon: 'utility:moneybag', cardClass: 'kpi-card kpi-card-ltv' },
    orders: { icon: 'utility:cart',     cardClass: 'kpi-card kpi-card-orders' },
    email:  { icon: 'utility:email',    cardClass: 'kpi-card kpi-card-email' },
    churn:  { icon: 'utility:shield',   cardClass: 'kpi-card kpi-card-churn' }
};

const NBA_ICON_MAP = {
    'Email':  { icon: 'utility:gift',   channelIcon: 'utility:email' },
    'Push':   { icon: 'utility:groups', channelIcon: 'utility:notification' },
    'In-App': { icon: 'utility:ribbon', channelIcon: 'utility:world' }
};

export default class UnifiedProfileInsights extends LightningElement {
    @api recordId;

    @track isLoading = true;
    @track errorMessage = null;
    @track kpis = [];
    @track nextBestActions = [];

    _wiredResult;

    @wire(getInsights, { individualId: '$recordId' })
    wiredInsights(result) {
        this._wiredResult = result;
        const { data, error } = result;
        this.isLoading = false;
        if (data) {
            this.errorMessage  = null;
            this.kpis          = this._buildKpis(data);
            this.nextBestActions = this._buildNba(data.nextBestActions || []);
        } else if (error) {
            this.errorMessage = error?.body?.message || 'Error al cargar insights.';
        }
    }

    get hasError()     { return !!this.errorMessage; }
    get hasNba()       { return this.nextBestActions.length > 0; }

    _buildKpis(d) {
        const formatMXN = v => v != null ? '$' + Number(v).toLocaleString('es-MX', { maximumFractionDigits: 0 }) : '—';
        return [
            {
                id: 1, ...ICON_MAP.ltv,
                label: 'Valor de Vida del Cliente', sublabel: 'LTV Proyectado',
                value: formatMXN(d.ltv), unit: 'MXN',
                trend: '+12%', trendUp: true
            },
            {
                id: 2, ...ICON_MAP.orders,
                label: 'Total de Compras', sublabel: 'Últimos 12 meses',
                value: d.totalOrders != null ? String(d.totalOrders) : '—', unit: 'órdenes',
                trend: '+5 vs año ant.', trendUp: true
            },
            {
                id: 3, ...ICON_MAP.email,
                label: 'Tasa de Apertura', sublabel: 'Emails (90 días)',
                value: d.emailOpenRate != null ? d.emailOpenRate + '%' : '—', unit: '',
                trend: '+8% vs promedio', trendUp: true
            },
            {
                id: 4, ...ICON_MAP.churn,
                label: 'Riesgo de Churn', sublabel: 'Modelo predictivo',
                value: d.churnLabel || '—',
                unit: d.churnProbability != null ? d.churnProbability + '% prob.' : '',
                trend: '-5% este mes', trendUp: true
            }
        ];
    }

    _buildNba(list) {
        return list.map((n, idx) => {
            const mapping = NBA_ICON_MAP[n.channel] || { icon: 'utility:favorite', channelIcon: 'utility:connected_apps' };
            return {
                id: idx + 1,
                action:      n.action,
                reason:      n.reason,
                score:       n.score,
                channel:     n.channel,
                icon:        mapping.icon,
                channelIcon: mapping.channelIcon
            };
        });
    }

    handleRefresh() {
        this.isLoading = true;
        refreshApex(this._wiredResult);
    }
}