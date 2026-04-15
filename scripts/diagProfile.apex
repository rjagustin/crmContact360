// Diagnóstico: llama getDCProfile con el ID real del ejemplo
String testId = 'qE7000009765186CAA';
UnifiedProfileController.DCProfileDTO result = UnifiedProfileController.getDCProfile(testId, 'UnifiedIndividual__dlm');
System.debug('=== getDCProfile result ===');
System.debug('profileId: '    + result.profileId);
System.debug('error: '        + result.error);
System.debug('fields count: ' + result.fields.size());
if (!result.fields.isEmpty()) {
    for (UnifiedProfileController.DCFieldDTO f : result.fields) {
        System.debug('  field: ' + f.label + ' = ' + f.value);
    }
}
System.debug('relatedObjects: ' + result.relatedObjects.size());
