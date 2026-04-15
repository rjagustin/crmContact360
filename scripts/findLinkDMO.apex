// Buscar todos los DMOs que contienen "Link" o "Individual" en el nombre
List<String> candidates = new List<String>{
    'UnifiedLinkssotIndividualCid__dlm',
    'ssot__UnifiedLinkIndividual__dlm',
    'UnifiedIndividualLink__dlm',
    'ssot__IndividualLink__dlm',
    'UnifiedssotIndividualLink__dlm'
};
for (String obj : candidates) {
    try {
        Schema.describeSObjects(new List<String>{ obj });
        System.debug('FOUND: ' + obj);
    } catch (Exception e) {
        System.debug('NOT FOUND: ' + obj);
    }
}
