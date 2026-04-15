import { LightningElement, api, wire, track } from 'lwc';
import { CurrentPageReference } from 'lightning/navigation';

// ── Mock activity feed ────────────────────────────────────────────────────────
const MOCK_FEED = [
    {
        id        : 1,
        type      : 'email',
        icon      : 'standard:email',
        iconClass : 'feed-icon-wrap color-blue',
        title     : 'Opened email',
        detail    : 'Spring Promo 2026',
        timestamp : '2026-04-03 · 9:14 AM',
        isToday   : false,
    },
    {
        id        : 2,
        type      : 'purchase',
        icon      : 'standard:orders',
        iconClass : 'feed-icon-wrap color-green',
        title     : 'Purchase completed',
        detail    : 'Order #45821 · $129.90',
        timestamp : '2026-04-01 · 3:42 PM',
        isToday   : false,
    },
    {
        id        : 3,
        type      : 'sms',
        icon      : 'standard:sms',
        iconClass : 'feed-icon-wrap color-teal',
        title     : 'Clicked SMS link',
        detail    : 'VIP Early Access — Spring 2026',
        timestamp : '2026-03-02 · 11:05 AM',
        isToday   : false,
    },
    {
        id        : 4,
        type      : 'support',
        icon      : 'standard:case',
        iconClass : 'feed-icon-wrap color-orange',
        title     : 'Support case opened',
        detail    : 'Case #8834 — Shipping delay',
        timestamp : '2026-02-18 · 10:30 AM',
        isToday   : false,
    },
    {
        id        : 5,
        type      : 'email',
        icon      : 'standard:email',
        iconClass : 'feed-icon-wrap color-blue',
        title     : 'Opened email',
        detail    : 'Re-engagement — Inactive 90d',
        timestamp : '2026-01-17 · 8:55 AM',
        isToday   : false,
    },
    {
        id        : 6,
        type      : 'purchase',
        icon      : 'standard:orders',
        iconClass : 'feed-icon-wrap color-green',
        title     : 'Purchase completed',
        detail    : 'Order #39204 · $74.50',
        timestamp : '2025-12-14 · 2:10 PM',
        isToday   : false,
    },
    {
        id        : 7,
        type      : 'push',
        icon      : 'standard:push_notification',
        iconClass : 'feed-icon-wrap color-purple',
        title     : 'Clicked push notification',
        detail    : 'Holiday Loyalty Rewards',
        timestamp : '2025-12-11 · 7:30 PM',
        isToday   : false,
    },
    {
        id        : 8,
        type      : 'email',
        icon      : 'standard:email',
        iconClass : 'feed-icon-wrap color-blue',
        title     : 'Clicked email link',
        detail    : 'Black Friday 2025',
        timestamp : '2025-11-26 · 12:02 PM',
        isToday   : false,
    },
    {
        id        : 9,
        type      : 'support',
        icon      : 'standard:case',
        iconClass : 'feed-icon-wrap color-orange',
        title     : 'Support case closed',
        detail    : 'Case #7701 — Product return resolved',
        timestamp : '2025-10-04 · 4:15 PM',
        isToday   : false,
    },
    {
        id        : 10,
        type      : 'email',
        icon      : 'standard:email',
        iconClass : 'feed-icon-wrap color-blue',
        title     : 'Opened email',
        detail    : 'Welcome Series — New Customers',
        timestamp : '2025-08-03 · 9:00 AM',
        isToday   : false,
    },
];

export default class DcProfileActivityFeed extends LightningElement {

    @api profileId;
    @track _resolvedId = null;
    @track _showAll    = false;

    @wire(CurrentPageReference)
    handlePageRef(ref) {
        const urlId = ref?.state?.c__id;
        const id    = urlId || this.profileId || null;
        if (id && id !== this._resolvedId) this._resolvedId = id;
    }

    get hasId()    { return !!this._resolvedId; }
    get feedCount(){ return MOCK_FEED.length; }

    get feedItems() {
        return this._showAll ? MOCK_FEED : MOCK_FEED.slice(0, 5);
    }

    get showMoreLabel() {
        return this._showAll
            ? 'Show less'
            : `Show all ${MOCK_FEED.length} activities`;
    }

    get hasMore() { return MOCK_FEED.length > 5; }

    handleToggleAll() {
        this._showAll = !this._showAll;
    }
}
