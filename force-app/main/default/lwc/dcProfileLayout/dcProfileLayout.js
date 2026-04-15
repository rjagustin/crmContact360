import { LightningElement, api, wire, track } from 'lwc';
import { CurrentPageReference } from 'lightning/navigation';

export default class DcProfileLayout extends LightningElement {

    /** Se puede pasar desde la FlexiPage como propiedad */
    @api profileId;

    @track _resolvedId = null;

    @wire(CurrentPageReference)
    handlePageRef(ref) {
        const urlId = ref?.state?.c__id;
        const id    = urlId || this.profileId || null;
        if (id && id !== this._resolvedId) this._resolvedId = id;
    }

    get resolvedProfileId() {
        return this._resolvedId;
    }

    get hasId() {
        return !!this._resolvedId;
    }
}
