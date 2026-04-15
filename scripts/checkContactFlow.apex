// Flujo completo: MD5 hash -> Link -> Contact Points
String profileId = '2def21cffb63a695065bc1bd8cdfaba3';

// Paso 1: obtener el UnifiedRecordId del perfil
List<SObject> uniRecs = Database.query(
    'SELECT Id, ssot__Id__c, ssot__PartyId__c ' +
    'FROM UnifiedIndividual__dlm ' +
    'WHERE ssot__Id__c = \'' + profileId + '\' LIMIT 1'
);
if (uniRecs.isEmpty()) { System.debug('No unified record found'); return; }
String unifiedId     = (String) uniRecs[0].get('ssot__Id__c');
String platformId    = (String) uniRecs[0].get('Id');
String partyId       = (String) uniRecs[0].get('ssot__PartyId__c');
System.debug('ssot__Id__c (MD5): ' + unifiedId);
System.debug('Id (platform):     ' + platformId);
System.debug('ssot__PartyId__c:  ' + partyId);

// Paso 2: buscar los links por UnifiedRecordId__c = MD5 hash
List<SObject> links = Database.query(
    'SELECT Id, UnifiedRecordId__c, SourceRecordId__c, ssot__DataSourceObjectId__c, ssot__DataSourceId__c ' +
    'FROM UnifiedLinkssotIndividualCid__dlm ' +
    'WHERE UnifiedRecordId__c = \'' + profileId + '\' LIMIT 10'
);
System.debug('Links count (by MD5): ' + links.size());
Set<String> sourceIds = new Set<String>();
for (SObject lnk : links) {
    String srcId = (String) lnk.get('SourceRecordId__c');
    String dso   = (String) lnk.get('ssot__DataSourceObjectId__c');
    String dsi   = (String) lnk.get('ssot__DataSourceId__c');
    System.debug('  SourceRecordId: ' + srcId + ' | DataSourceObj: ' + dso + ' | DataSourceId: ' + dsi);
    if (String.isNotBlank(srcId)) sourceIds.add(srcId);
}

// Paso 3: buscar contact point emails por ssot__PartyId__c = sourceId
if (!sourceIds.isEmpty()) {
    System.debug('Searching emails for sourceIds: ' + sourceIds);
    List<SObject> emails = Database.query(
        'SELECT Id, ssot__EmailAddress__c, ssot__IsPrimary__c, ssot__PartyId__c ' +
        'FROM ssot__ContactPointEmail__dlm ' +
        'WHERE ssot__PartyId__c IN (\'' + String.join(new List<String>(sourceIds), '\',\'') + '\') LIMIT 10'
    );
    System.debug('Emails by PartyId=SourceRecordId: ' + emails.size());
    for (SObject em : emails) {
        System.debug('  Email: ' + em.get('ssot__EmailAddress__c') + ' primary=' + em.get('ssot__IsPrimary__c'));
    }

    // También probar por ssot__IndividualId__c
    List<SObject> emails2 = Database.query(
        'SELECT Id, ssot__EmailAddress__c, ssot__IsPrimary__c, ssot__IndividualId__c ' +
        'FROM ssot__ContactPointEmail__dlm ' +
        'WHERE ssot__IndividualId__c IN (\'' + String.join(new List<String>(sourceIds), '\',\'') + '\') LIMIT 10'
    );
    System.debug('Emails by IndividualId=SourceRecordId: ' + emails2.size());
}

// Paso 4: también probar buscar por partyId directamente en contact points
if (String.isNotBlank(partyId)) {
    List<SObject> emailsParty = Database.query(
        'SELECT Id, ssot__EmailAddress__c, ssot__IsPrimary__c ' +
        'FROM ssot__ContactPointEmail__dlm ' +
        'WHERE ssot__PartyId__c = \'' + partyId + '\' LIMIT 5'
    );
    System.debug('Emails by direct partyId (' + partyId + '): ' + emailsParty.size());
}
