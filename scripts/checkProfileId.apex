// Buscar el registro qE7000009765186CAA y ver TODOS sus campos relevantes
List<SObject> recs = Database.query(
    'SELECT Id, ssot__Id__c, ssot__FirstName__c, ssot__LastName__c, ' +
    'ssot__PartyId__c, ssot__ExternalRecordId__c, ssot__ExternalSourceId__c ' +
    'FROM UnifiedIndividual__dlm ' +
    'WHERE Id = \'qE7000009765186CAA\' LIMIT 1'
);
if (!recs.isEmpty()) {
    SObject r = recs[0];
    System.debug('Id (Salesforce):        ' + r.get('Id'));
    System.debug('ssot__Id__c:            ' + r.get('ssot__Id__c'));
    System.debug('ssot__PartyId__c:       ' + r.get('ssot__PartyId__c'));
    System.debug('ssot__ExternalRecordId: ' + r.get('ssot__ExternalRecordId__c'));
    System.debug('ssot__ExternalSourceId: ' + r.get('ssot__ExternalSourceId__c'));
    System.debug('ssot__FirstName__c:     ' + r.get('ssot__FirstName__c'));
} else {
    System.debug('No record found');
}
