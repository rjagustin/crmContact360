// Verificar que getContactPoints funciona con un DC profileId
// usando el MD5 hash de nuestro perfil de prueba
String profileId = '2def21cffb63a695065bc1bd8cdfaba3';
List<UnifiedProfileController.ContactPointDTO> points = 
    UnifiedProfileController.getContactPoints(profileId);
System.debug('Contact Points count: ' + points.size());
for (UnifiedProfileController.ContactPointDTO cp : points) {
    System.debug('  type=' + cp.type + ' value=' + cp.value + ' source=' + cp.source);
}
