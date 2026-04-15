// Verificar campos de UnifiedLinkssotIndividualCid__dlm para el perfil de prueba
// El Id de plataforma de UnifiedIndividual__dlm es qE7000009765186CAA
List<SObject> links = Database.query(
    'SELECT Id, ssot__UnifiedRecordId__c, ssot__SourceRecordId__c, ' +
    'ssot__DataSourceObjectId__c, ssot__DataSourceId__c ' +
    'FROM UnifiedLinkssotIndividualCid__dlm ' +
    'WHERE ssot__UnifiedRecordId__c = \'qE7000009765186CAA\' ' +
    'LIMIT 5'
);
System.debug('Link count: ' + links.size());
for (SObject r : links) {
    System.debug('UnifiedRecordId:    ' + r.get('ssot__UnifiedRecordId__c'));
    System.debug('SourceRecordId:     ' + r.get('ssot__SourceRecordId__c'));
    System.debug('DataSourceObjectId: ' + r.get('ssot__DataSourceObjectId__c'));
    System.debug('DataSourceId:       ' + r.get('ssot__DataSourceId__c'));
    System.debug('---');
}

// Ahora ver qué campos tiene ssot__Individual__dlm para ese mismo registro
// usando ssot__PartyId__c que obtenemos de UnifiedIndividual__dlm
List<SObject> uniRecs = Database.query(
    'SELECT Id, ssot__FirstName__c, ssot__LastName__c, ssot__PartyId__c ' +
    'FROM UnifiedIndividual__dlm ' +
    'WHERE ssot__Id__c = \'2def21cffb63a695065bc1bd8cdfaba3\' LIMIT 1'
);
if (!uniRecs.isEmpty()) {
    String partyId = (String) uniRecs[0].get('ssot__PartyId__c');
    System.debug('PartyId from UnifiedssotIndividualCid: ' + partyId);
    System.debug('Platform Id: ' + uniRecs[0].get('Id'));
    
    // Buscar en UnifiedLinkssotIndividualCid usando el platform Id
    String platformId = (String) uniRecs[0].get('Id');
    List<SObject> links2 = Database.query(
        'SELECT Id, ssot__UnifiedRecordId__c, ssot__SourceRecordId__c, ssot__DataSourceObjectId__c ' +
        'FROM UnifiedLinkssotIndividualCid__dlm ' +
        'WHERE ssot__UnifiedRecordId__c = \'' + platformId + '\' LIMIT 5'
    );
    System.debug('Links via platform Id: ' + links2.size());
    for (SObject lnk : links2) {
        System.debug('  SourceRecordId: ' + lnk.get('ssot__SourceRecordId__c'));
        System.debug('  DataSourceObj:  ' + lnk.get('ssot__DataSourceObjectId__c'));
    }
    
    // Buscar contact points unificados por el SourceRecordId
    if (!links2.isEmpty()) {
        String sourceId = (String) links2[0].get('ssot__SourceRecordId__c');
        System.debug('Searching contact points for sourceId: ' + sourceId);
        List<SObject> emails = Database.query(
            'SELECT Id, ssot__EmailAddress__c, ssot__PartyId__c FROM ssot__ContactPointEmail__dlm ' +
            'WHERE ssot__PartyId__c = \'' + sourceId + '\' LIMIT 3'
        );
        System.debug('Emails by SourceRecordId: ' + emails.size());
    }
}
