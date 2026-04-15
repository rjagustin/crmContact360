// Inspeccionar campos de cada DMO disponible
List<String> dmoNames = new List<String>{
    'UnifiedIndividual__dlm',
    'ssot__Individual__dlm',
    'ssot__ContactPointEmail__dlm',
    'ssot__ContactPointPhone__dlm',
    'ssot__ContactPointAddress__dlm',
    'ssot__SalesOrder__dlm',
    'ssot__EmailEngagement__dlm'
};
for (String name : dmoNames) {
    try {
        Schema.DescribeSObjectResult d = Schema.describeSObjects(new List<String>{name})[0];
        Map<String, Schema.SObjectField> fields = d.fields.getMap();
        List<String> fieldNames = new List<String>(fields.keySet());
        fieldNames.sort();
        System.debug('=== ' + name + ' (' + fieldNames.size() + ' fields) ===');
        List<String> chunk = new List<String>();
        for (String f : fieldNames) {
            chunk.add(f);
            if (chunk.size() == 10) {
                System.debug(String.join(chunk, ', '));
                chunk.clear();
            }
        }
        if (!chunk.isEmpty()) System.debug(String.join(chunk, ', '));
    } catch (Exception e) {
        System.debug('ERROR ' + name + ': ' + e.getMessage());
    }
}
