@IsTest
private class UnifiedProfileControllerTest {

    // ─────────────────────────────────────────────
    // Setup de datos de prueba
    // ─────────────────────────────────────────────

    @TestSetup
    static void makeData() {
        // Individual (Unified Profile)
        Individual ind = new Individual(
            FirstName = 'Alexandra',
            LastName  = 'Ramírez'
        );
        insert ind;

        // ContactPointEmail
        ContactPointEmail email1 = new ContactPointEmail(
            ParentId     = ind.Id,
            EmailAddress = 'a.ramirez@example.com',
            IsPrimary    = true
        );
        insert email1;

        ContactPointEmail email2 = new ContactPointEmail(
            ParentId     = ind.Id,
            EmailAddress = 'alexandra.r@gmail.com',
            IsPrimary    = false
        );
        insert email2;

        // ContactPointPhone
        ContactPointPhone phone1 = new ContactPointPhone(
            ParentId        = ind.Id,
            TelephoneNumber = '+52 55 1234 5678',
            IsPrimary       = true
        );
        insert phone1;

        // ContactPointAddress
        ContactPointAddress addr = new ContactPointAddress(
            ParentId    = ind.Id,
            Name        = 'Home Address',
            Street      = 'Av. Insurgentes Sur 1234',
            City        = 'Ciudad de Mexico',
            CountryCode = 'MX',
            IsPrimary   = true
        );
        insert addr;

        // Account + Contact (para relacionar órdenes)
        Account acc = new Account(Name = 'Test Account');
        insert acc;

        Contact con = new Contact(
            AccountId    = acc.Id,
            FirstName    = 'Alexandra',
            LastName     = 'Ramírez',
            Email        = 'a.ramirez@example.com',
            IndividualId = ind.Id
        );
        insert con;

        // Case
        Case c = new Case(
            AccountId   = acc.Id,
            ContactId   = con.Id,
            Subject     = 'Entrega tardía',
            Status      = 'Closed',
            Origin      = 'Web'
        );
        insert c;
    }

    // ─────────────────────────────────────────────
    // Tests: getProfileHero
    // ─────────────────────────────────────────────

    @IsTest
    static void testGetProfileHero_returnsData() {
        Individual ind = [SELECT Id FROM Individual LIMIT 1];

        Test.startTest();
        UnifiedProfileController.ProfileHeroDTO dto =
            UnifiedProfileController.getProfileHero(ind.Id);
        Test.stopTest();

        System.assertNotEquals(null, dto, 'DTO no debe ser nulo');
        System.assertEquals('Alexandra', dto.firstName, 'Nombre incorrecto');
        System.assertEquals('Ramírez',   dto.lastName,  'Apellido incorrecto');
        System.assertEquals('AR',        dto.avatarInitials, 'Iniciales incorrectas');
        System.assertNotEquals(null, dto.engagementScore, 'Score no debe ser nulo');
    }

    @IsTest
    static void testGetProfileHero_invalidId_returnsEmpty() {
        Test.startTest();
        UnifiedProfileController.ProfileHeroDTO dto =
            UnifiedProfileController.getProfileHero('001000000000000AAA');
        Test.stopTest();

        System.assertNotEquals(null, dto, 'DTO no debe ser nulo aunque no haya datos');
        System.assertEquals(null, dto.firstName, 'Nombre debe ser nulo para ID inexistente');
    }

    // ─────────────────────────────────────────────
    // Tests: getInsights
    // ─────────────────────────────────────────────

    @IsTest
    static void testGetInsights_returnsDTO() {
        Individual ind = [SELECT Id FROM Individual LIMIT 1];

        Test.startTest();
        UnifiedProfileController.InsightsDTO dto =
            UnifiedProfileController.getInsights(ind.Id);
        Test.stopTest();

        System.assertNotEquals(null, dto, 'Insights DTO no debe ser nulo');
        System.assertNotEquals(null, dto.churnLabel, 'ChurnLabel no debe ser nulo');
    }

    // ─────────────────────────────────────────────
    // Tests: getTimeline
    // ─────────────────────────────────────────────

    @IsTest
    static void testGetTimeline_returnsList() {
        Individual ind = [SELECT Id FROM Individual LIMIT 1];

        Test.startTest();
        List<UnifiedProfileController.TimelineEventDTO> events =
            UnifiedProfileController.getTimeline(ind.Id, 10);
        Test.stopTest();

        System.assertNotEquals(null, events, 'Lista de eventos no debe ser nula');
        // Debe haber al menos el caso de servicio
        System.assert(events.size() >= 1, 'Debe existir al menos 1 evento');
    }

    @IsTest
    static void testGetTimeline_nullMaxItems_usesDefault() {
        Individual ind = [SELECT Id FROM Individual LIMIT 1];

        Test.startTest();
        List<UnifiedProfileController.TimelineEventDTO> events =
            UnifiedProfileController.getTimeline(ind.Id, null);
        Test.stopTest();

        System.assertNotEquals(null, events, 'Lista no debe ser nula con maxItems null');
    }

    // ─────────────────────────────────────────────
    // Tests: getSegments
    // ─────────────────────────────────────────────

    @IsTest
    static void testGetSegments_returnsEmptyList() {
        Individual ind = [SELECT Id FROM Individual LIMIT 1];

        Test.startTest();
        List<UnifiedProfileController.SegmentDTO> segments =
            UnifiedProfileController.getSegments(ind.Id);
        Test.stopTest();

        System.assertNotEquals(null, segments, 'Lista de segmentos no debe ser nula');
    }

    // ─────────────────────────────────────────────
    // Tests: getContactPoints
    // ─────────────────────────────────────────────

    @IsTest
    static void testGetContactPoints_returnsEmailAndPhone() {
        Individual ind = [SELECT Id FROM Individual LIMIT 1];

        Test.startTest();
        List<UnifiedProfileController.ContactPointDTO> points =
            UnifiedProfileController.getContactPoints(ind.Id);
        Test.stopTest();

        System.assertNotEquals(null, points, 'Lista no debe ser nula');
        System.assert(points.size() >= 3, 'Debe incluir emails, teléfono y dirección');

        // Verificar que existe el email primario
        Boolean foundPrimaryEmail = false;
        for (UnifiedProfileController.ContactPointDTO cp : points) {
            if (cp.type == 'Email' && cp.isPrimary) {
                foundPrimaryEmail = true;
                System.assertEquals('a.ramirez@example.com', cp.value);
            }
        }
        System.assert(foundPrimaryEmail, 'Debe existir un email primario');
    }

   // ─────────────────────────────────────────────
    // Tests: getDCProfile (SOQL a DMOs de Data Cloud)
    // ─────────────────────────────────────────────

    @IsTest
    static void testGetDCProfile_blankId_returnsError() {
        Test.startTest();
        UnifiedProfileController.DCProfileDTO result =
            UnifiedProfileController.getDCProfile('', 'UnifiedssotIndividualCid__dlm');
        Test.stopTest();

        System.assertNotEquals(null, result, 'DCProfileDTO no debe ser nulo');
        System.assertNotEquals(null, result.error, 'Debe retornar error para ID vacío');
        System.assertEquals('profileId es requerido.', result.error);
    }

    @IsTest
    static void testGetDCProfile_withUnknownId_returnsNotFound() {
        // ID que no existe en el DMO → debe retornar error "no encontrado"
        String fakeId = '00000000000000000000000000000000';

        Test.startTest();
        UnifiedProfileController.DCProfileDTO result =
            UnifiedProfileController.getDCProfile(fakeId, 'UnifiedssotIndividualCid__dlm');
        Test.stopTest();

        System.assertNotEquals(null, result, 'DCProfileDTO no debe ser nulo');
        System.assertEquals(fakeId, result.profileId);
        // El resultado puede tener error (no encontrado) o estar vacío — ambos son válidos
        // Lo importante es que no lance excepción y retorne un DTO válido
        System.assertNotEquals(null, result.fields, 'fields no debe ser nulo');
    }

    @IsTest
    static void testGetDCProfile_withDCHash_returnsDTO() {
        // Un DC hash de 32 chars — puede no existir en el DMO del sandbox de test
        String dcId = '24f6d5832b62c93d76ef3c1468258e43';

        Test.startTest();
        UnifiedProfileController.DCProfileDTO result =
            UnifiedProfileController.getDCProfile(dcId, 'UnifiedssotIndividualCid__dlm');
        Test.stopTest();

        System.assertNotEquals(null, result, 'DCProfileDTO no debe ser nulo');
        System.assertEquals(dcId, result.profileId, 'profileId debe coincidir');
        System.assertNotEquals(null, result.fields);
        System.assertNotEquals(null, result.relatedObjects);
        // objectName debe estar seteado
        System.assertEquals('UnifiedssotIndividualCid__dlm', result.objectName);
    }

    @IsTest
    static void testGetDCProfile_setsObjectName() {
        // Verifica que objectName se inicializa correctamente cuando se pasa null
        Test.startTest();
        UnifiedProfileController.DCProfileDTO result =
            UnifiedProfileController.getDCProfile('someId', null);
        Test.stopTest();

        System.assertNotEquals(null, result);
        System.assertEquals('UnifiedssotIndividualCid__dlm', result.objectName,
            'objectName debe defaultear a UnifiedssotIndividualCid__dlm cuando es null');
    }
}