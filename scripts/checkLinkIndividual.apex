// Verificar campos de UnifiedLinkIndividualCid__dlm
List<SObject> links = Database.query(
    'SELECT Id, ssot__UnifiedRecordId__c, ssot__SourceRecordId__c, ssot__IndividualId__c, ssot__DataSourceObjectId__c ' +
    'FROM UnifiedLinkIndividualCid__dlm ' +
    'WHERE ssot__UnifiedRecordId__c = \'qE7000009765186CAA\' ' +
    'LIMIT 5'
);
System.debug('Link count: ' + links.size());
for (SObject r : links) {
    System.debug('Id:                    ' + r.get('Id'));
    System.debug('UnifiedRecordId__c:    ' + r.get('ssot__UnifiedRecordId__c'));
    System.debug('SourceRecordId__c:     ' + r.get('ssot__SourceRecordId__c'));
    System.debug('IndividualId__c:       ' + r.get('ssot__IndividualId__c'));
    System.debug('DataSourceObjectId__c: ' + r.get('ssot__DataSourceObjectId__c'));
    System.debug('---');
}
