declare module "@salesforce/apex/UnifiedProfileController.getUnifiedProfiles" {
  export default function getUnifiedProfiles(param: {searchTerm: any, pageSize: any, pageNumber: any}): Promise<any>;
}
declare module "@salesforce/apex/UnifiedProfileController.getProfileHero" {
  export default function getProfileHero(param: {unifiedIndividualId: any}): Promise<any>;
}
declare module "@salesforce/apex/UnifiedProfileController.getDCProfile" {
  export default function getDCProfile(param: {profileId: any, objectName: any}): Promise<any>;
}
declare module "@salesforce/apex/UnifiedProfileController.getInsights" {
  export default function getInsights(param: {individualId: any}): Promise<any>;
}
declare module "@salesforce/apex/UnifiedProfileController.getTimeline" {
  export default function getTimeline(param: {individualId: any, maxItems: any}): Promise<any>;
}
declare module "@salesforce/apex/UnifiedProfileController.getSegments" {
  export default function getSegments(param: {individualId: any}): Promise<any>;
}
declare module "@salesforce/apex/UnifiedProfileController.getContactPoints" {
  export default function getContactPoints(param: {unifiedId: any}): Promise<any>;
}
