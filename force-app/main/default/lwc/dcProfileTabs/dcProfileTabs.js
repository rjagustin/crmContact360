import { LightningElement, api, track, wire } from 'lwc';
import { CurrentPageReference } from 'lightning/navigation';
import getTimeline from '@salesforce/apex/UnifiedProfileController.getTimeline';
import getContactPoints from '@salesforce/apex/UnifiedProfileController.getContactPoints';
import getDCProfile from '@salesforce/apex/UnifiedProfileController.getDCProfile';

// ── Configuración de tabs ────────────────────────────────────────────────────
const TABS = [
    { id: 'activity', label: 'Customer Activity', icon: 'utility:activity' },
    { id: 'insights', label: 'Customer Insights',  icon: 'utility:insights' },
    { id: 'detail',   label: 'Detail',             icon: 'utility:list'    },
];

// ── Mock: scores por día (0=Dom … 6=Sáb) ───────────────────────────────────
const MOCK_DAY_SCORES = [
    { key: 0, label: 'Dom', score: 12 },
    { key: 1, label: 'Lun', score: 87 },
    { key: 2, label: 'Mar', score: 95 },
    { key: 3, label: 'Mié', score: 72 },
    { key: 4, label: 'Jue', score: 60 },
    { key: 5, label: 'Vie', score: 45 },
    { key: 6, label: 'Sáb', score: 18 },
];

// ── Mock: scores por hora (0-23) ────────────────────────────────────────────
const MOCK_HOUR_SCORES = Array.from({ length: 24 }, (_, h) => {
    // Picos a las 9-11am y 2-4pm
    const score =
        h >= 9  && h <= 11 ? 70 + Math.round(Math.random() * 25) :
        h >= 14 && h <= 16 ? 60 + Math.round(Math.random() * 30) :
        h >= 7  && h <= 18 ? 20 + Math.round(Math.random() * 25) :
        Math.round(Math.random() * 15);
    return { key: h, label: `${String(h).padStart(2,'0')}h`, score };
});

// ── Mock: engagement history ─────────────────────────────────────────────────
const MOCK_ENGAGEMENT = [
    { id: 1, date: '2026-04-10', channel: 'Email',    action: 'Opened',   subject: 'Oferta de primavera',    icon: 'standard:email',             iconClass: 'eng-icon bg-blue'   },
    { id: 2, date: '2026-04-08', channel: 'SMS',      action: 'Clicked',  subject: 'Recordatorio de cita',   icon: 'standard:sms',               iconClass: 'eng-icon bg-teal'   },
    { id: 3, date: '2026-04-05', channel: 'Email',    action: 'Bounced',  subject: 'Newsletter Abril',       icon: 'standard:email',             iconClass: 'eng-icon bg-blue'   },
    { id: 4, date: '2026-03-28', channel: 'Push',     action: 'Clicked',  subject: 'Promo fin de semana',    icon: 'standard:push_notification', iconClass: 'eng-icon bg-purple' },
    { id: 5, date: '2026-03-20', channel: 'Email',    action: 'Opened',   subject: 'Bienvenida al programa', icon: 'standard:email',             iconClass: 'eng-icon bg-blue'   },
    { id: 6, date: '2026-03-15', channel: 'WhatsApp', action: 'Replied',  subject: 'Consulta de soporte',    icon: 'utility:chat',               iconClass: 'eng-icon bg-green'  },
];

// ── Mock: contact points (insights tab) ─────────────────────────────────────
const MOCK_CP = [
    { id: 1, type: 'Email',    value: 'john.doe@example.com',  isPrimary: true,  source: 'Salesforce CRM' },
    { id: 2, type: 'Email',    value: 'jdoe@personal.net',     isPrimary: false, source: 'Commerce Cloud' },
    { id: 3, type: 'Teléfono', value: '+54 11 4567-8901',       isPrimary: true,  source: 'Salesforce CRM' },
    { id: 4, type: 'Dirección',value: 'Av. Corrientes 1234, Buenos Aires', isPrimary: true, source: 'Commerce Cloud' },
];

// ── Mock: KPIs insights ──────────────────────────────────────────────────────
const MOCK_KPIS = [
    { id: 1, label: 'LTV Estimado',      value: '$12,450',  icon: 'utility:money',          trend: '+8%',  trendUp: true  },
    { id: 2, label: 'Órdenes Totales',   value: '23',       icon: 'standard:orders',         trend: '+2',   trendUp: true  },
    { id: 3, label: 'Email Open Rate',   value: '42%',      icon: 'standard:email',          trend: '-3%',  trendUp: false },
    { id: 4, label: 'Churn Probability', value: 'Bajo',     icon: 'utility:warning',         trend: '9%',   trendUp: true  },
];

// ── Helpers de color ─────────────────────────────────────────────────────────
// Devuelve una clase CSS predefinida (intensity-1 … intensity-10)
// LWC no admite style={expr} dinámico — se usan clases hardcodeadas en CSS
function scoreToClass(score, max) {
    const pct   = max > 0 ? score / max : 0;
    const level = Math.max(1, Math.round(pct * 10)); // 1–10
    return `heat-cell intensity-${level}`;
}

export default class DcProfileTabs extends LightningElement {

    @api profileId;

    @track _resolvedId  = null;
    @track activeTab    = 'activity';

    // ── Page ref ─────────────────────────────────────────────────────────────
    @wire(CurrentPageReference)
    handlePageRef(ref) {
        const urlId = ref?.state?.c__id;
        const id    = urlId || this.profileId || null;
        if (id && id !== this._resolvedId) this._resolvedId = id;
    }

    // ── Apex: timeline (activity tab) ────────────────────────────────────────
    @track _timelineRaw  = [];
    @track _timelineErr  = null;

    @wire(getTimeline, { individualId: '$_resolvedId', maxItems: 20 })
    wiredTimeline({ data, error }) {
        if (data)  { this._timelineRaw = data; this._timelineErr = null; }
        if (error) { this._timelineErr = error?.body?.message || 'Error timeline'; }
    }

    // ── Apex: contact points (insights tab) ──────────────────────────────────
    @track _cpRaw  = [];
    @track _cpErr  = null;

    @wire(getContactPoints, { unifiedId: '$_resolvedId' })
    wiredCP({ data, error }) {
        if (data)  { this._cpRaw = data; this._cpErr = null; }
        if (error) { this._cpErr = error?.body?.message || 'Error contact points'; }
    }

    // ── Apex: DCProfile relatedObjects (detail tab) ───────────────────────────
    @track _profileRaw  = null;
    @track _profileErr  = null;

    @wire(getDCProfile, { profileId: '$_resolvedId', objectName: 'UnifiedIndividual__dlm' })
    wiredProfile({ data, error }) {
        if (data)  { this._profileRaw = data; this._profileErr = null; }
        if (error) { this._profileErr = error?.body?.message || 'Error perfil'; }
    }

    // ── Tab navigation ────────────────────────────────────────────────────────
    get tabs() {
        return TABS.map(t => ({
            ...t,
            isActive  : t.id === this.activeTab,
            tabClass  : `tab-btn${t.id === this.activeTab ? ' tab-btn--active' : ''}`,
        }));
    }

    handleTabClick(evt) {
        this.activeTab = evt.currentTarget.dataset.tab;
    }

    get isActivity() { return this.activeTab === 'activity'; }
    get isInsights() { return this.activeTab === 'insights'; }
    get isDetail()   { return this.activeTab === 'detail';   }
    get hasId()      { return !!this._resolvedId; }

    // ════════════════════════════════════════════════════════════════════════
    // CUSTOMER ACTIVITY TAB
    // ════════════════════════════════════════════════════════════════════════

    // ── Best Time: días ──────────────────────────────────────────────────────
    get dayHeatmap() {
        const max = Math.max(...MOCK_DAY_SCORES.map(d => d.score));
        return MOCK_DAY_SCORES.map(d => ({
            ...d,
            cellClass : scoreToClass(d.score, max),
            title     : `Score: ${d.score}`,
        }));
    }

    get bestDay() {
        return MOCK_DAY_SCORES.reduce((a, b) => b.score > a.score ? b : a).label;
    }

    // ── Best Time: horas ─────────────────────────────────────────────────────
    get hourHeatmap() {
        const max = Math.max(...MOCK_HOUR_SCORES.map(h => h.score));
        return MOCK_HOUR_SCORES.map(h => ({
            ...h,
            cellClass : scoreToClass(h.score, max),
            title     : `Score: ${h.score}`,
        }));
    }

    get bestHour() {
        const best = MOCK_HOUR_SCORES.reduce((a, b) => b.score > a.score ? b : a);
        return best.label;
    }

    // ── Engagement history ───────────────────────────────────────────────────
    get engagementHistory() {
        // Si hay datos reales del wire los usamos; si no, mock
        const src = this._timelineRaw?.length ? this._timelineRaw : null;
        if (src) {
            return src.map((e, i) => ({
                id       : e.id || i,
                date     : e.eventDate ? e.eventDate.substring(0, 10) : '—',
                channel  : e.channel || e.tag || '—',
                action   : e.title   || '—',
                subject  : e.description || '',
                icon     : 'utility:activity',
                iconClass: 'eng-icon bg-blue',
            }));
        }
        return MOCK_ENGAGEMENT;
    }

    get hasEngagement() { return this.engagementHistory.length > 0; }

    // ════════════════════════════════════════════════════════════════════════
    // CUSTOMER INSIGHTS TAB
    // ════════════════════════════════════════════════════════════════════════

    get kpis() { return MOCK_KPIS; }

    get contactPoints() {
        const src = this._cpRaw?.length ? this._cpRaw : MOCK_CP;
        return src.map((cp, i) => ({
            ...cp,
            key      : cp.id || i,
            typeIcon : cp.type === 'Email'     ? 'standard:email'
                     : cp.type === 'Teléfono' || cp.type === 'Telefono' ? 'utility:call'
                     : cp.type === 'SMS'       ? 'standard:sms'
                     : 'utility:location',
            badgeClass: cp.isPrimary ? 'cp-badge cp-badge--primary' : 'cp-badge',
        }));
    }

    get hasCP() { return this.contactPoints.length > 0; }

    // ════════════════════════════════════════════════════════════════════════
    // DETAIL TAB
    // ════════════════════════════════════════════════════════════════════════

    get profileFields() {
        return (this._profileRaw?.fields || [])
            .filter(f => f.value && f.value !== 'null')
            .map((f, i) => ({ ...f, key: i }));
    }

    get relatedObjects() {
        return (this._profileRaw?.relatedObjects || []).map((rel, ri) => ({
            ...rel,
            key    : ri,
            records: (rel.records || []).map((row, rri) => ({
                key   : rri,
                fields: (row || []).map((f, fi) => ({ ...f, key: fi })),
            })),
        }));
    }

    get hasFields()   { return this.profileFields.length > 0; }
    get hasRelated()  { return this.relatedObjects.length > 0; }
    get detailError() { return this._profileErr; }
    get detailLoading() {
        return !!this._resolvedId && !this._profileRaw && !this._profileErr;
    }
}
