// Verificar qué valor tiene UnifiedRecordId__c en los registros del Link DMO
// y comparar con los dos formatos de ID del perfil unificado

// Obtener el perfil unificado de prueba
List<SObject> uniRecs = Database.query(
    'SELECT Id, ssot__Id__c FROM UnifiedIndividual__dlm ' +
    'WHERE ssot__Id__c = \'2def21cffb63a695065bc1bd8cdfaba3\' LIMIT 1'
);
if (!uniRecs.isEmpty()) {
    System.debug('Platform Id (Id):       ' + uniRecs[0].get('Id'));
    System.debug('Hash MD5 (ssot__Id__c): ' + uniRecs[0].get('ssot__Id__c'));
}

// Ver qué valores reales tiene UnifiedRecordId__c en los links
List<SObject> links = Database.query(
    'SELECT Id, UnifiedRecordId__c, SourceRecordId__c, ssot__DataSourceObjectId__c ' +
    'FROM UnifiedLinkssotIndividualCid__dlm LIMIT 5'
);
System.debug('Sample links:');
for (SObject lnk : links) {
    System.debug('  UnifiedRecordId__c: ' + lnk.get('UnifiedRecordId__c'));
    System.debug('  SourceRecordId__c:  ' + lnk.get('SourceRecordId__c'));
    System.debug('  DataSourceObj:      ' + lnk.get('ssot__DataSourceObjectId__c'));
    System.debug('---');
}
