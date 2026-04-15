// Confirmar que UnifiedRecordId__c = ssot__Id__c del perfil unificado
String profileId = '2def21cffb63a695065bc1bd8cdfaba3'; // MD5 de nuestro perfil de prueba

List<SObject> links = Database.query(
    'SELECT Id, UnifiedRecordId__c, SourceRecordId__c, ssot__DataSourceObjectId__c ' +
    'FROM UnifiedLinkssotIndividualCid__dlm ' +
    'WHERE UnifiedRecordId__c = \'' + profileId + '\' LIMIT 10'
);
System.debug('Links para profileId=' + profileId + ': ' + links.size());
for (SObject lnk : links) {
    System.debug('  UnifiedRecordId__c: ' + lnk.get('UnifiedRecordId__c'));
    System.debug('  SourceRecordId__c:  ' + lnk.get('SourceRecordId__c'));
    System.debug('  DataSourceObj:      ' + lnk.get('ssot__DataSourceObjectId__c'));
}

// Confirmar que es = ssot__Id__c del UnifiedIndividual__dlm
List<SObject> uniRecs = Database.query(
    'SELECT Id, ssot__Id__c FROM UnifiedIndividual__dlm ' +
    'WHERE ssot__Id__c = \'' + profileId + '\' LIMIT 1'
);
System.debug('UnifiedssotIndividual ssot__Id__c: ' + (uniRecs.isEmpty() ? 'NOT FOUND' : uniRecs[0].get('ssot__Id__c')));
System.debug('Match con UnifiedRecordId__c: ' + (!links.isEmpty() && links[0].get('UnifiedRecordId__c') == profileId));
