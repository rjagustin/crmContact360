import { LightningElement, api, wire, track } from 'lwc';
import { CurrentPageReference } from 'lightning/navigation';

// ── Mock de campañas ordenadas por ID ────────────────────────────────────────
const MOCK_CAMPAIGNS = [
    {
        id          : 'CMP-0001',
        name        : 'Welcome Series — New Customers',
        status      : 'Completed',
        channel     : 'Email',
        startDate   : '2025-08-01',
        endDate     : '2025-08-15',
        response    : 'Opened',
        responseDate: '2025-08-03',
    },
    {
        id          : 'CMP-0004',
        name        : 'Black Friday 2025',
        status      : 'Completed',
        channel     : 'Email',
        startDate   : '2025-11-25',
        endDate     : '2025-11-30',
        response    : 'Clicked',
        responseDate: '2025-11-26',
    },
    {
        id          : 'CMP-0007',
        name        : 'Holiday Loyalty Rewards',
        status      : 'Completed',
        channel     : 'Push',
        startDate   : '2025-12-10',
        endDate     : '2025-12-24',
        response    : 'Converted',
        responseDate: '2025-12-14',
    },
    {
        id          : 'CMP-0011',
        name        : 'Re-engagement — Inactive 90d',
        status      : 'Completed',
        channel     : 'Email',
        startDate   : '2026-01-15',
        endDate     : '2026-01-29',
        response    : 'Opened',
        responseDate: '2026-01-17',
    },
    {
        id          : 'CMP-0015',
        name        : 'VIP Early Access — Spring 2026',
        status      : 'Completed',
        channel     : 'SMS',
        startDate   : '2026-03-01',
        endDate     : '2026-03-07',
        response    : 'Clicked',
        responseDate: '2026-03-02',
    },
    {
        id          : 'CMP-0018',
        name        : 'Spring Promo 2026',
        status      : 'Active',
        channel     : 'Email',
        startDate   : '2026-04-01',
        endDate     : '2026-04-30',
        response    : 'Opened',
        responseDate: '2026-04-03',
    },
];

// Mapeo de canal → icono
const CHANNEL_ICON = {
    'Email'    : 'standard:email',
    'SMS'      : 'standard:sms',
    'Push'     : 'standard:push_notification',
    'WhatsApp' : 'utility:chat',
    'Social'   : 'utility:world',
};

// Mapeo de respuesta → clase badge
const RESPONSE_CLASS = {
    'Converted' : 'badge badge--green',
    'Clicked'   : 'badge badge--blue',
    'Opened'    : 'badge badge--teal',
    'Bounced'   : 'badge badge--red',
    'Opted Out' : 'badge badge--red',
};

export default class DcProfileCampaigns extends LightningElement {

    @api profileId;
    @track _resolvedId = null;
    @track _showAll    = false;

    static PREVIEW = 2;

    @wire(CurrentPageReference)
    handlePageRef(ref) {
        const urlId = ref?.state?.c__id;
        const id    = urlId || this.profileId || null;
        if (id && id !== this._resolvedId) this._resolvedId = id;
    }

    get _allCampaigns() {
        return [...MOCK_CAMPAIGNS]
            .sort((a, b) => a.id.localeCompare(b.id))
            .map(c => ({
                ...c,
                channelIcon   : CHANNEL_ICON[c.channel] || 'utility:broadcast',
                responseClass : RESPONSE_CLASS[c.response] || 'badge badge--grey',
                statusClass   : c.status === 'Active' ? 'status-dot status-dot--active'
                                                       : 'status-dot status-dot--done',
                isActive      : c.status === 'Active',
            }));
    }

    get campaigns() {
        return this._showAll
            ? this._allCampaigns
            : this._allCampaigns.slice(0, DcProfileCampaigns.PREVIEW);
    }

    get hasMore()       { return this._allCampaigns.length > DcProfileCampaigns.PREVIEW; }
    get remainingCount(){ return this._allCampaigns.length - DcProfileCampaigns.PREVIEW; }
    get showMoreLabel() {
        return this._showAll
            ? 'Show less'
            : `View ${this.remainingCount} more campaigns`;
    }
    get showMoreIcon()  { return this._showAll ? 'utility:chevronup' : 'utility:chevrondown'; }

    get hasId()         { return !!this._resolvedId; }
    get campaignCount() { return this._allCampaigns.length; }

    handleToggleAll() {
        this._showAll = !this._showAll;
    }
}
