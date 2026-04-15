// Verificar cómo se relacionan los DMOs
// Buscar el campo partyid en UnifiedIndividual__dlm
// y probar una query real con el ID conocido
String testProfileId = '24f6d5832b62c93d76ef3c1468258e43';

// Query 1: UnifiedIndividual__dlm por Id
try {
    List<UnifiedIndividual__dlm> recs = [
        SELECT Id, ssot__FirstName__c, ssot__LastName__c, ssot__PersonName__c,
               ssot__PartyId__c, ssot__BirthDate__c, ssot__Id__c
        FROM UnifiedIndividual__dlm
        WHERE Id = :testProfileId
        LIMIT 1
    ];
    System.debug('UnifiedIndividual__dlm by Id: ' + recs.size() + ' → ' + JSON.serialize(recs));
} catch(Exception e) {
    System.debug('Error UnifiedIndividual__dlm by Id: ' + e.getMessage());
}

// Query 2: Intentar por ssot__Id__c
try {
    List<UnifiedIndividual__dlm> recs = [
        SELECT Id, ssot__FirstName__c, ssot__LastName__c, ssot__PartyId__c, ssot__Id__c
        FROM UnifiedIndividual__dlm
        WHERE ssot__Id__c = :testProfileId
        LIMIT 1
    ];
    System.debug('UnifiedIndividual__dlm by ssot__Id__c: ' + recs.size() + ' → ' + JSON.serialize(recs));
} catch(Exception e) {
    System.debug('Error ssot__Id__c: ' + e.getMessage());
}

// Query 3: Listar primeros registros de UnifiedIndividual__dlm para ver qué hay
try {
    List<UnifiedIndividual__dlm> recs = [
        SELECT Id, ssot__FirstName__c, ssot__LastName__c, ssot__PersonName__c, ssot__PartyId__c, ssot__Id__c
        FROM UnifiedIndividual__dlm
        LIMIT 3
    ];
    System.debug('UnifiedIndividual__dlm FIRST 3: ' + recs.size() + ' → ' + JSON.serialize(recs));
} catch(Exception e) {
    System.debug('Error listing UnifiedIndividual__dlm: ' + e.getMessage());
}

// Query 4: ssot__Individual__dlm primeros registros
try {
    List<ssot__Individual__dlm> recs = [
        SELECT Id, ssot__FirstName__c, ssot__LastName__c, ssot__PartyId__c,
               ssot__BirthDate__c, ssot__Occupation__c, ssot__YearlyIncome__c
        FROM ssot__Individual__dlm
        LIMIT 3
    ];
    System.debug('ssot__Individual__dlm FIRST 3: ' + recs.size() + ' → ' + JSON.serialize(recs));
} catch(Exception e) {
    System.debug('Error ssot__Individual__dlm: ' + e.getMessage());
}
