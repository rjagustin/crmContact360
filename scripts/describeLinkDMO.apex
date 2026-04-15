// Obtener los campos reales de UnifiedLinkssotIndividualCid__dlm
List<SObject> links = Database.query(
    'SELECT Id FROM UnifiedLinkssotIndividualCid__dlm LIMIT 1'
);
System.debug('Got record: ' + (links.isEmpty() ? 'NONE' : links[0].Id));

Map<String, Schema.SObjectField> fields = Schema.getGlobalDescribe()
    .get('UnifiedLinkssotIndividualCid__dlm')
    .getDescribe()
    .fields
    .getMap();

System.debug('Total fields: ' + fields.size());
for (String fn : fields.keySet()) {
    System.debug('FIELD: ' + fn);
}
