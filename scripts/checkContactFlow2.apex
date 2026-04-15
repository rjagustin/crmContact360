// Primero confirmar campos de ssot__ContactPointEmail__dlm
// y luego el flujo completo
String profileId = '2def21cffb63a695065bc1bd8cdfaba3';

// Paso 1: obtener el UnifiedRecordId del perfil
List<SObject> uniRecs = Database.query(
    'SELECT Id, ssot__Id__c, ssot__PartyId__c ' +
    'FROM UnifiedIndividual__dlm ' +
    'WHERE ssot__Id__c = \'' + profileId + '\' LIMIT 1'
);
if (uniRecs.isEmpty()) { System.debug('No unified record found'); return; }
String partyId = (String) uniRecs[0].get('ssot__PartyId__c');
System.debug('partyId: ' + partyId);

// Paso 2: links
List<SObject> links = Database.query(
    'SELECT Id, UnifiedRecordId__c, SourceRecordId__c, ssot__DataSourceObjectId__c ' +
    'FROM UnifiedLinkssotIndividualCid__dlm ' +
    'WHERE UnifiedRecordId__c = \'' + profileId + '\' LIMIT 10'
);
System.debug('Links count: ' + links.size());
Set<String> sourceIds = new Set<String>();
for (SObject lnk : links) {
    String srcId = (String) lnk.get('SourceRecordId__c');
    String dso   = (String) lnk.get('ssot__DataSourceObjectId__c');
    System.debug('  SourceRecordId: ' + srcId + ' | DataSourceObj: ' + dso);
    if (String.isNotBlank(srcId)) sourceIds.add(srcId);
}
System.debug('sourceIds: ' + sourceIds);

// Paso 3: probar campos de ssot__ContactPointEmail__dlm
try {
    List<SObject> r = Database.query('SELECT Id, ssot__EmailAddress__c, ssot__ActiveFromDate__c, ssot__PartyId__c FROM ssot__ContactPointEmail__dlm LIMIT 1');
    System.debug('CPEmail fields OK: ' + r);
} catch(Exception e) { System.debug('CPEmail probe FAIL: ' + e.getMessage()); }

// Paso 4: buscar emails por PartyId = source IDs
if (!sourceIds.isEmpty()) {
    String inClause = '\'' + String.join(new List<String>(sourceIds), '\',\'') + '\'';
    
    try {
        List<SObject> emails = Database.query(
            'SELECT Id, ssot__EmailAddress__c, ssot__PartyId__c ' +
            'FROM ssot__ContactPointEmail__dlm ' +
            'WHERE ssot__PartyId__c IN (' + inClause + ') LIMIT 10'
        );
        System.debug('Emails by PartyId=SourceRecordId: ' + emails.size());
        for (SObject em : emails) {
            System.debug('  Email: ' + em.get('ssot__EmailAddress__c') + ' | PartyId: ' + em.get('ssot__PartyId__c'));
        }
    } catch(Exception e) { System.debug('emails by PartyId FAIL: ' + e.getMessage()); }

    // Probar por ssot__IndividualId__c
    try {
        List<SObject> emails = Database.query(
            'SELECT Id, ssot__EmailAddress__c, ssot__IndividualId__c ' +
            'FROM ssot__ContactPointEmail__dlm ' +
            'WHERE ssot__IndividualId__c IN (' + inClause + ') LIMIT 10'
        );
        System.debug('Emails by IndividualId=SourceRecordId: ' + emails.size());
    } catch(Exception e) { System.debug('emails by IndividualId FAIL: ' + e.getMessage()); }
}

// Paso 5: probar buscar directamente con partyId de UnifiedssotIndividual
if (String.isNotBlank(partyId)) {
    try {
        List<SObject> emails = Database.query(
            'SELECT Id, ssot__EmailAddress__c ' +
            'FROM ssot__ContactPointEmail__dlm ' +
            'WHERE ssot__PartyId__c = \'' + partyId + '\' LIMIT 5'
        );
        System.debug('Emails by direct partyId: ' + emails.size());
    } catch(Exception e) { System.debug('direct partyId FAIL: ' + e.getMessage()); }
}
