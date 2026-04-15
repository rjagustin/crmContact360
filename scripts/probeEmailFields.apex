// Solo verificar campos disponibles en ssot__ContactPointEmail__dlm
// Probando campo por campo
try {
    List<SObject> r = Database.query('SELECT Id, ssot__EmailAddress__c FROM ssot__ContactPointEmail__dlm LIMIT 1');
    System.debug('ssot__EmailAddress__c OK: ' + r);
} catch(Exception e) { System.debug('ssot__EmailAddress__c FAIL: ' + e.getMessage()); }

try {
    List<SObject> r = Database.query('SELECT Id, ssot__PartyId__c FROM ssot__ContactPointEmail__dlm LIMIT 1');
    System.debug('ssot__PartyId__c OK: ' + r);
} catch(Exception e) { System.debug('ssot__PartyId__c FAIL: ' + e.getMessage()); }

try {
    List<SObject> r = Database.query('SELECT Id, ssot__IndividualId__c FROM ssot__ContactPointEmail__dlm LIMIT 1');
    System.debug('ssot__IndividualId__c OK: ' + r);
} catch(Exception e) { System.debug('ssot__IndividualId__c FAIL: ' + e.getMessage()); }

try {
    List<SObject> r = Database.query('SELECT Id, ssot__IsPrimary__c FROM ssot__ContactPointEmail__dlm LIMIT 1');
    System.debug('ssot__IsPrimary__c OK: ' + r);
} catch(Exception e) { System.debug('ssot__IsPrimary__c FAIL: ' + e.getMessage()); }

try {
    List<SObject> r = Database.query('SELECT Id, ssot__FormattedAddress__c FROM ssot__ContactPointEmail__dlm LIMIT 1');
    System.debug('ssot__FormattedAddress__c FAIL expected: ' + r);
} catch(Exception e) { System.debug('ssot__FormattedAddress__c FAIL OK: ' + e.getMessage().left(50)); }
