import { LightningElement, api, track, wire } from 'lwc';
import { refreshApex } from '@salesforce/apex';
import getProfileHero from '@salesforce/apex/UnifiedProfileController.getProfileHero';

export default class UnifiedProfileHero extends LightningElement {
    @api recordId;

    @track profile = {};
    @track isLoading = true;
    @track errorMessage = null;

    _wiredResult;

    @wire(getProfileHero, { individualId: '$recordId' })
    wiredProfile(result) {
        this._wiredResult = result;
        const { data, error } = result;
        this.isLoading = false;
        if (data) {
            this.profile      = data;
            this.errorMessage = null;
        } else if (error) {
            this.errorMessage = error?.body?.message || 'Error al cargar el perfil.';
        }
    }

    get firstName()       { return this.profile?.firstName       || ''; }
    get lastName()        { return this.profile?.lastName        || ''; }
    get email()           { return this.profile?.email           || '—'; }
    get phone()           { return this.profile?.phone           || '—'; }
    get city()            { return this.profile?.city            || ''; }
    get country()         { return this.profile?.country         || ''; }
    get loyaltyTier()     { return this.profile?.loyaltyTier     || '—'; }
    get engagementScore() { return this.profile?.engagementScore ?? 0; }
    get lastInteraction() { return this.profile?.lastInteraction || null; }
    get profileSource()   { return this.profile?.profileSource   || '—'; }
    get avatarInitials()  { return this.profile?.avatarInitials  || '??'; }

    get loyaltyBadgeClass() {
        const tier = (this.loyaltyTier || '').toLowerCase();
        if (tier === 'platinum') return 'loyalty-badge loyalty-platinum';
        if (tier === 'gold')     return 'loyalty-badge loyalty-gold';
        if (tier === 'silver')   return 'loyalty-badge loyalty-silver';
        return 'loyalty-badge loyalty-bronze';
    }

    get scoreBarStyle() {
        const score = Math.min(Math.max(this.engagementScore, 0), 100);
        return `width: ${score}%`;
    }

    get scoreColorClass() {
        const score = this.engagementScore;
        if (score >= 80) return 'score-high';
        if (score >= 50) return 'score-medium';
        return 'score-low';
    }

    get formattedLastInteraction() {
        if (!this.lastInteraction) return '—';
        const date = new Date(this.lastInteraction);
        return date.toLocaleDateString('es-MX', {
            day: '2-digit', month: 'short', year: 'numeric',
            hour: '2-digit', minute: '2-digit'
        });
    }

    get fullName() {
        return `${this.firstName} ${this.lastName}`.trim() || '—';
    }

    get locationLabel() {
        const parts = [this.city, this.country].filter(Boolean);
        return parts.join(', ') || '—';
    }

    get hasError() { return !!this.errorMessage; }

    handleRefresh() {
        this.isLoading = true;
        refreshApex(this._wiredResult);
    }
}