import { LightningElement, track, wire } from 'lwc';
import { refreshApex } from '@salesforce/apex';
import { NavigationMixin } from 'lightning/navigation';
import getUnifiedProfiles from '@salesforce/apex/UnifiedProfileController.getUnifiedProfiles';

const PAGE_SIZE = 20;
const SEARCH_DELAY = 400; // ms debounce

export default class UnifiedProfileList extends NavigationMixin(LightningElement) {

    @track records      = [];
    @track isLoading    = true;
    @track errorMessage;
    @track searchTerm   = '';   // valor que va al @wire (con debounce)
    @track inputValue   = '';   // valor visual del input (inmediato)
    @track pageNumber   = 1;
    @track isLastPage   = false;

    _searchTimer;
    _wiredResult;

    // ── Wire ───────────────────────────────────────────────────────────────

    @wire(getUnifiedProfiles, {
        searchTerm : '$searchTerm',
        pageSize   : PAGE_SIZE,
        pageNumber : '$pageNumber'
    })
    wiredProfiles(result) {
        this._wiredResult = result;
        this.isLoading    = false;
        const { data, error } = result;
        if (data) {
            if (data.error) {
                this.errorMessage = data.error;
                this.records      = [];
            } else {
                this.errorMessage = undefined;
                this.records      = data.records || [];
                this.isLastPage   = this.records.length < PAGE_SIZE;
            }
        } else if (error) {
            this.errorMessage = error?.body?.message || error?.message || 'Error al consultar Data Cloud.';
            this.records      = [];
        }
    }

    // ── Search ─────────────────────────────────────────────────────────────

    handleSearch(evt) {
        const val = evt.target.value;
        this.inputValue = val;          // actualiza el input visualmente de inmediato
        clearTimeout(this._searchTimer);
        // eslint-disable-next-line @lwc/lwc/no-async-operation
        this._searchTimer = setTimeout(() => {
            this.isLoading  = true;
            this.pageNumber = 1;
            this.searchTerm = val;      // dispara el @wire
        }, SEARCH_DELAY);
    }

    clearSearch() {
        this.isLoading  = true;
        this.inputValue = '';
        this.searchTerm = '';
        this.pageNumber = 1;
    }

    // ── Pagination ─────────────────────────────────────────────────────────

    prevPage() {
        if (this.pageNumber > 1) {
            this.isLoading  = true;
            this.pageNumber -= 1;
        }
    }

    nextPage() {
        if (!this.isLastPage) {
            this.isLoading  = true;
            this.pageNumber += 1;
        }
    }

    // ── Refresh ────────────────────────────────────────────────────────────

    loadProfiles() {
        this.isLoading = true;
        if (this._wiredResult) {
            refreshApex(this._wiredResult).finally(() => {
                this.isLoading = false;
            });
        }
    }

    // ── Navigation ─────────────────────────────────────────────────────────

    handleViewDetail(evt) {
        const profileId = evt.currentTarget.dataset.id;
        this[NavigationMixin.Navigate]({
            type  : 'standard__navItemPage',
            attributes: {
                apiName: 'Unified_Profile_Explorer'
            },
            state: {
                c__id        : profileId,
                c__objectName: 'UnifiedssotIndividualCid__dlm'
            }
        });
    }

    // ── Getters ────────────────────────────────────────────────────────────

    get hasRecords() {
        return !this.isLoading && this.records && this.records.length > 0;
    }

    get isEmpty() {
        return !this.isLoading && !this.errorMessage && (!this.records || this.records.length === 0);
    }

    get hasError() {
        return !!this.errorMessage;
    }

    get isFirstPage() {
        return this.pageNumber <= 1;
    }
}