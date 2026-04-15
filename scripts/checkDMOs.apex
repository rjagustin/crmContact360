List<String> dmoNames = new List<String>{
    'UnifiedIndividual__dlm',
    'UnifiedIndividual__dlm',
    'ssot__Individual__dlm',
    'ssot__ContactPointEmail__dlm',
    'ssot__ContactPointPhone__dlm',
    'ssot__ContactPointAddress__dlm',
    'ssot__SalesOrder__dlm',
    'ssot__EmailEngagement__dlm',
    'ssot__OrderProduct__dlm',
    'UnifiedssotContactPointEmailCio__dlm',
    'UnifiedssotContactPointPhoneCio__dlm',
    'UnifiedssotContactPointAddressCio__dlm'
};
List<String> found = new List<String>();
List<String> missing = new List<String>();
for (String name : dmoNames) {
    try {
        Schema.DescribeSObjectResult d = Schema.describeSObjects(new List<String>{name})[0];
        found.add(name + ' → ' + d.getLabel());
    } catch (Exception e) {
        missing.add(name);
    }
}
System.debug('=== FOUND DMOs ===');
for (String s : found) System.debug(s);
System.debug('=== MISSING DMOs ===');
for (String s : missing) System.debug(s);
