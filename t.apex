String profileId = 'a8d66c6c11eec777138afe00ba873f5e';
List<SObject> emailLinks = Database.query('SELECT Id, UnifiedRecordId__c, SourceRecordId__c FROM UnifiedLinkssotContactPointEmailCid__dlm WHERE UnifiedRecordId__c = :profileId LIMIT 10');
System.debug('EmailLinks: ' + emailLinks.size());
for(SObject r : emailLinks){ System.debug('EL: UnifiedRecordId=' + r.get('UnifiedRecordId__c') + ' SourceRecordId=' + r.get('SourceRecordId__c') + ' Id=' + r.get('Id')); }
Set<String> srcIds = new Set<String>();
for(SObject r : emailLinks) srcIds.add(String.valueOf(r.get('SourceRecordId__c')));
Set<String> uids = new Set<String>();
for(SObject r : emailLinks) uids.add(String.valueOf(r.get('UnifiedRecordId__c')));
List<SObject> bySrc = Database.query('SELECT ssot__Id__c, ssot__EmailAddress__c FROM UnifiedssotContactPointEmailCid__dlm WHERE ssot__Id__c IN :srcIds LIMIT 10');
System.debug('Emails by SourceRecordId: ' + bySrc.size());
List<SObject> byUid = Database.query('SELECT ssot__Id__c, ssot__EmailAddress__c FROM UnifiedssotContactPointEmailCid__dlm WHERE ssot__Id__c IN :uids LIMIT 10');
System.debug('Emails by UnifiedRecordId: ' + byUid.size());
for(SObject r : byUid){ System.debug('Email: ' + r.get('ssot__EmailAddress__c')); }