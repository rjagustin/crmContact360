// Probar campos candidatos en UnifiedLinkssotIndividualCid__dlm
// Intentar de a pocos campos para identificar los disponibles
try {
    List<SObject> r = Database.query('SELECT Id, ssot__IndividualId__c FROM UnifiedLinkssotIndividualCid__dlm LIMIT 1');
    System.debug('ssot__IndividualId__c: OK = ' + r);
} catch(Exception e) { System.debug('ssot__IndividualId__c: FAIL - ' + e.getMessage()); }

try {
    List<SObject> r = Database.query('SELECT Id, ssot__UnifiedIndividualId__c FROM UnifiedLinkssotIndividualCid__dlm LIMIT 1');
    System.debug('ssot__UnifiedIndividualId__c: OK = ' + r);
} catch(Exception e) { System.debug('ssot__UnifiedIndividualId__c: FAIL - ' + e.getMessage()); }

try {
    List<SObject> r = Database.query('SELECT Id, UnifiedssotIndividualCid__c FROM UnifiedLinkssotIndividualCid__dlm LIMIT 1');
    System.debug('UnifiedssotIndividualCid__c: OK = ' + r);
} catch(Exception e) { System.debug('UnifiedssotIndividualCid__c: FAIL - ' + e.getMessage()); }

try {
    List<SObject> r = Database.query('SELECT Id, ssot__SourceRecordId__c FROM UnifiedLinkssotIndividualCid__dlm LIMIT 1');
    System.debug('ssot__SourceRecordId__c: OK = ' + r);
} catch(Exception e) { System.debug('ssot__SourceRecordId__c: FAIL - ' + e.getMessage()); }

try {
    List<SObject> r = Database.query('SELECT Id, ssot__DataSourceObjectId__c FROM UnifiedLinkssotIndividualCid__dlm LIMIT 1');
    System.debug('ssot__DataSourceObjectId__c: OK = ' + r);
} catch(Exception e) { System.debug('ssot__DataSourceObjectId__c: FAIL - ' + e.getMessage()); }

try {
    List<SObject> r = Database.query('SELECT Id, ssot__DataSourceId__c FROM UnifiedLinkssotIndividualCid__dlm LIMIT 1');
    System.debug('ssot__DataSourceId__c: OK = ' + r);
} catch(Exception e) { System.debug('ssot__DataSourceId__c: FAIL - ' + e.getMessage()); }

try {
    List<SObject> r = Database.query('SELECT Id, ssot__PartyId__c FROM UnifiedLinkssotIndividualCid__dlm LIMIT 1');
    System.debug('ssot__PartyId__c: OK = ' + r);
} catch(Exception e) { System.debug('ssot__PartyId__c: FAIL - ' + e.getMessage()); }

try {
    List<SObject> r = Database.query('SELECT Id, UnifiedRecordId__c FROM UnifiedLinkssotIndividualCid__dlm LIMIT 1');
    System.debug('UnifiedRecordId__c: OK = ' + r);
} catch(Exception e) { System.debug('UnifiedRecordId__c: FAIL - ' + e.getMessage()); }

try {
    List<SObject> r = Database.query('SELECT Id, SourceRecordId__c FROM UnifiedLinkssotIndividualCid__dlm LIMIT 1');
    System.debug('SourceRecordId__c: OK = ' + r);
} catch(Exception e) { System.debug('SourceRecordId__c: FAIL - ' + e.getMessage()); }
