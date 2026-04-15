// Probar campos adicionales de los 3 contact point DMOs
// ContactPointEmail - campos extra
try {
    List<SObject> r = Database.query('SELECT Id, ssot__EmailAddress__c, ssot__PartyId__c, ssot__ContactPointType__c, ssot__ActiveFromDate__c, ssot__BestTimeToContactEndTime__c FROM ssot__ContactPointEmail__dlm LIMIT 1');
    System.debug('CPEmail extra fields OK: ' + r);
} catch(Exception e) { System.debug('CPEmail extra FAIL: ' + e.getMessage().left(80)); }

// Probar ssot__ContactPointPhone__dlm
try {
    List<SObject> r = Database.query('SELECT Id, ssot__TelephoneNumber__c, ssot__PartyId__c FROM ssot__ContactPointPhone__dlm LIMIT 1');
    System.debug('CPPhone OK: ' + r);
} catch(Exception e) { System.debug('CPPhone FAIL: ' + e.getMessage().left(80)); }

try {
    List<SObject> r = Database.query('SELECT Id, ssot__FormattedE164PhoneNumber__c FROM ssot__ContactPointPhone__dlm LIMIT 1');
    System.debug('CPPhone FormattedE164 OK: ' + r);
} catch(Exception e) { System.debug('CPPhone FormattedE164 FAIL: ' + e.getMessage().left(80)); }

// ssot__ContactPointAddress__dlm
try {
    List<SObject> r = Database.query('SELECT Id, ssot__AddressLine1__c, ssot__CityName__c, ssot__StateProvinceName__c, ssot__PostalCodeText__c, ssot__CountryName__c, ssot__PartyId__c FROM ssot__ContactPointAddress__dlm LIMIT 1');
    System.debug('CPAddress OK: ' + r);
} catch(Exception e) { System.debug('CPAddress FAIL: ' + e.getMessage().left(80)); }

// Ahora el flujo real para el perfil de prueba
String profileId = '2def21cffb63a695065bc1bd8cdfaba3';
List<SObject> links = Database.query(
    'SELECT Id, UnifiedRecordId__c, SourceRecordId__c, ssot__DataSourceObjectId__c ' +
    'FROM UnifiedLinkssotIndividualCid__dlm ' +
    'WHERE UnifiedRecordId__c = \'' + profileId + '\' LIMIT 10'
);
System.debug('Links for profile: ' + links.size());
Set<String> sourceIds = new Set<String>();
for (SObject lnk : links) {
    String srcId = (String) lnk.get('SourceRecordId__c');
    System.debug('  src: ' + srcId + ' obj: ' + lnk.get('ssot__DataSourceObjectId__c'));
    if (String.isNotBlank(srcId)) sourceIds.add(srcId);
}

if (!sourceIds.isEmpty()) {
    String inC = '\'' + String.join(new List<String>(sourceIds), '\',\'') + '\'';
    
    // Emails
    List<SObject> emails = Database.query('SELECT Id, ssot__EmailAddress__c, ssot__PartyId__c FROM ssot__ContactPointEmail__dlm WHERE ssot__PartyId__c IN (' + inC + ') LIMIT 10');
    System.debug('Emails found: ' + emails.size());
    for (SObject e : emails) System.debug('  email: ' + e.get('ssot__EmailAddress__c'));
    
    // Phones
    try {
        List<SObject> phones = Database.query('SELECT Id, ssot__TelephoneNumber__c, ssot__PartyId__c FROM ssot__ContactPointPhone__dlm WHERE ssot__PartyId__c IN (' + inC + ') LIMIT 10');
        System.debug('Phones found: ' + phones.size());
        for (SObject p : phones) System.debug('  phone: ' + p.get('ssot__TelephoneNumber__c'));
    } catch(Exception ex) { System.debug('Phones FAIL: ' + ex.getMessage().left(80)); }
    
    // Addresses
    try {
        List<SObject> addrs = Database.query('SELECT Id, ssot__AddressLine1__c, ssot__CityName__c, ssot__CountryName__c, ssot__PartyId__c FROM ssot__ContactPointAddress__dlm WHERE ssot__PartyId__c IN (' + inC + ') LIMIT 10');
        System.debug('Addresses found: ' + addrs.size());
        for (SObject a : addrs) System.debug('  addr: ' + a.get('ssot__AddressLine1__c') + ', ' + a.get('ssot__CityName__c'));
    } catch(Exception ex) { System.debug('Addresses FAIL: ' + ex.getMessage().left(80)); }
}
