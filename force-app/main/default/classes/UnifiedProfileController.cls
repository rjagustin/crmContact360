public with sharing class UnifiedProfileController {

    // ── DTOs ──────────────────────────────────────────────────────────────────

    public class ProfileHeroDTO {
        @AuraEnabled public String  firstName       { get; set; }
        @AuraEnabled public String  lastName        { get; set; }
        @AuraEnabled public String  email           { get; set; }
        @AuraEnabled public String  phone           { get; set; }
        @AuraEnabled public String  city            { get; set; }
        @AuraEnabled public String  country         { get; set; }
        @AuraEnabled public String  loyaltyTier     { get; set; }
        @AuraEnabled public Integer engagementScore { get; set; }
        @AuraEnabled public String  lastInteraction { get; set; }
        @AuraEnabled public String  profileSource   { get; set; }
        @AuraEnabled public String  avatarInitials  { get; set; }
        @AuraEnabled public String  individualId    { get; set; }
    }

    public class InsightsDTO {
        @AuraEnabled public Decimal ltv              { get; set; }
        @AuraEnabled public Integer totalOrders      { get; set; }
        @AuraEnabled public Decimal emailOpenRate    { get; set; }
        @AuraEnabled public Decimal churnProbability { get; set; }
        @AuraEnabled public String  churnLabel       { get; set; }
        @AuraEnabled public List<NextBestActionDTO> nextBestActions { get; set; }
    }

    public class NextBestActionDTO {
        @AuraEnabled public String  action  { get; set; }
        @AuraEnabled public String  reason  { get; set; }
        @AuraEnabled public Integer score   { get; set; }
        @AuraEnabled public String  channel { get; set; }
    }

    public class TimelineEventDTO {
        @AuraEnabled public String id          { get; set; }
        @AuraEnabled public String type        { get; set; }
        @AuraEnabled public String title       { get; set; }
        @AuraEnabled public String description { get; set; }
        @AuraEnabled public String channel     { get; set; }
        @AuraEnabled public String eventDate   { get; set; }
        @AuraEnabled public String tag         { get; set; }
    }

    public class SegmentDTO {
        @AuraEnabled public String id          { get; set; }
        @AuraEnabled public String name        { get; set; }
        @AuraEnabled public String description { get; set; }
        @AuraEnabled public String memberSince { get; set; }
        @AuraEnabled public String segmentType { get; set; }
    }

    public class ContactPointDTO {
        @AuraEnabled public String  id                 { get; set; }
        @AuraEnabled public String  type               { get; set; }
        @AuraEnabled public String  value              { get; set; }
        @AuraEnabled public String  source             { get; set; }
        @AuraEnabled public Boolean isPrimary          { get; set; }
        @AuraEnabled public String  dataSourceId       { get; set; }
        @AuraEnabled public String  dataSourceObjectId { get; set; }
    }

    public class DCFieldDTO {
        @AuraEnabled public String label   { get; set; }
        @AuraEnabled public String apiName { get; set; }
        @AuraEnabled public String value   { get; set; }
        @AuraEnabled public String type    { get; set; }
    }

    public class DCRelatedDTO {
        @AuraEnabled public String              objectLabel { get; set; }
        @AuraEnabled public String              objectName  { get; set; }
        @AuraEnabled public List<List<DCFieldDTO>> records  { get; set; }
    }

    public class DCProfileDTO {
        @AuraEnabled public String             profileId      { get; set; }
        @AuraEnabled public String             objectName     { get; set; }
        @AuraEnabled public List<DCFieldDTO>   fields         { get; set; }
        @AuraEnabled public List<DCRelatedDTO> relatedObjects { get; set; }
        @AuraEnabled public String             error          { get; set; }
        @AuraEnabled public Boolean            fromDataCloud  { get; set; }
    }

    public class UnifiedProfileSummaryDTO {
        @AuraEnabled public String id        { get; set; }
        @AuraEnabled public String firstName { get; set; }
        @AuraEnabled public String lastName  { get; set; }
        @AuraEnabled public String fullName  { get; set; }
    }

    public class UnifiedProfileListDTO {
        @AuraEnabled public List<UnifiedProfileSummaryDTO> records    { get; set; }
        @AuraEnabled public Integer                        totalCount { get; set; }
        @AuraEnabled public String                         error      { get; set; }
    }

    // ── GET UNIFIED PROFILES ──────────────────────────────────────────────────

    @AuraEnabled(cacheable=true)
    public static UnifiedProfileListDTO getUnifiedProfiles(String searchTerm, Integer pageSize, Integer pageNumber) {
        UnifiedProfileListDTO result = new UnifiedProfileListDTO();
        result.records    = new List<UnifiedProfileSummaryDTO>();
        result.totalCount = 0;
        try {
            Integer pSize  = (pageSize  != null && pageSize  > 0) ? Math.min(pageSize, 200) : 20;
            Integer pNum   = (pageNumber != null && pageNumber > 0) ? pageNumber : 1;
            Integer offset = (pNum - 1) * pSize;

            String soql = 'SELECT ssot__Id__c, ssot__FirstName__c, ssot__LastName__c, ssot__PersonName__c '
                        + 'FROM UnifiedssotIndividualCid__dlm ';

            if (String.isNotBlank(searchTerm)) {
                String esc = String.escapeSingleQuotes(searchTerm.trim());
                soql += 'WHERE ssot__FirstName__c LIKE \'%' + esc + '%\' '
                      + 'OR ssot__LastName__c LIKE \'%' + esc + '%\' '
                      + 'OR ssot__PersonName__c LIKE \'%' + esc + '%\' ';
                      + 'OR ssot__Id__c LIKE \'%' + esc + '%\' ';
            }
            soql += 'ORDER BY ssot__LastName__c ASC, ssot__FirstName__c ASC '
                  + 'LIMIT ' + pSize + ' OFFSET ' + offset;

            for (SObject r : Database.query(soql)) {
                UnifiedProfileSummaryDTO s = new UnifiedProfileSummaryDTO();
                s.id        = (String) r.get('ssot__Id__c');
                s.firstName = (String) r.get('ssot__FirstName__c');
                s.lastName  = (String) r.get('ssot__LastName__c');
                String pName = (String) r.get('ssot__PersonName__c');
                s.fullName = String.isNotBlank(pName) ? pName
                    : (((String.isNotBlank(s.firstName) ? s.firstName : '') + ' '
                       + (String.isNotBlank(s.lastName)  ? s.lastName  : '')).trim());
                if (String.isBlank(s.fullName)) s.fullName = s.id;
                result.records.add(s);
            }
            result.totalCount = result.records.size();
        } catch (Exception ex) {
            result.error = ex.getMessage();
        }
        return result;
    }

    // ── GET PROFILE HERO ──────────────────────────────────────────────────────
    // Fuente: UnifiedssotIndividualCid__dlm + Unified Link tables para email/telefono

    @AuraEnabled(cacheable=false)
    public static ProfileHeroDTO getProfileHero(String unifiedIndividualId) {
        ProfileHeroDTO dto = new ProfileHeroDTO();
        dto.individualId    = unifiedIndividualId;
        dto.profileSource   = 'Data Cloud - Unified Individual';
        dto.loyaltyTier     = '-';
        dto.engagementScore = 0;
        if (String.isBlank(unifiedIndividualId)) return dto;

        try {
            // Nombre desde UnifiedssotIndividualCid__dlm
            List<UnifiedssotIndividualCid__dlm> uniRecs = [
                SELECT ssot__FirstName__c, ssot__LastName__c, ssot__PersonName__c,
                       ssot__LastModifiedDate__c
                FROM   UnifiedssotIndividualCid__dlm
                WHERE  ssot__Id__c = :unifiedIndividualId
                LIMIT  1
            ];
            if (!uniRecs.isEmpty()) {
                UnifiedssotIndividualCid__dlm u = uniRecs[0];
                dto.firstName = u.ssot__FirstName__c;
                dto.lastName  = u.ssot__LastName__c;
                if (String.isBlank(dto.firstName) && String.isBlank(dto.lastName)
                        && String.isNotBlank(u.ssot__PersonName__c)) {
                    List<String> parts = u.ssot__PersonName__c.split(' ', 2);
                    dto.firstName = parts[0];
                    dto.lastName  = parts.size() > 1 ? parts[1] : '';
                }
                dto.lastInteraction = u.ssot__LastModifiedDate__c != null
                    ? String.valueOf(u.ssot__LastModifiedDate__c) : String.valueOf(System.now());
            }
            dto.avatarInitials = buildInitials(dto.firstName, dto.lastName);


        } catch (Exception ex) {
            throw new AuraHandledException('Error obteniendo perfil: ' + ex.getMessage());
        }
        return dto;
    }

    // ── GET DC PROFILE ────────────────────────────────────────────────────────
    // Fuente: UnifiedssotIndividualCid__dlm + Unified Link tables
    // Pattern: UnifiedRecordId__c = profileId, SourceRecordId__c = ssot__Id__c del DMO hijo

    @AuraEnabled(cacheable=true)
    public static DCProfileDTO getDCProfile(String profileId, String objectName) {
        DCProfileDTO result = new DCProfileDTO();
        result.profileId      = profileId;
        result.objectName     = String.isNotBlank(objectName) ? objectName : 'UnifiedssotIndividualCid__dlm';
        result.fields         = new List<DCFieldDTO>();
        result.relatedObjects = new List<DCRelatedDTO>();
        result.fromDataCloud  = true;

        if (String.isBlank(profileId)) {
            result.error = 'profileId es requerido.';
            return result;
        }

        try {
            // 1. UnifiedssotIndividualCid__dlm
            List<UnifiedssotIndividualCid__dlm> uniRecs = [
                SELECT Id, ssot__Id__c,
                       ssot__FirstName__c, ssot__LastName__c, ssot__PersonName__c,
                       ssot__BirthDate__c, ssot__GenderId__c, ssot__Salutation__c,
                       ssot__TitleName__c, ssot__PhotoUrl__c, ssot__PartyId__c,
                       ssot__PrimaryAccountId__c, ssot__ExternalRecordId__c,
                       ssot__ExternalSourceId__c, ssot__CreatedDate__c, ssot__LastModifiedDate__c
                FROM   UnifiedssotIndividualCid__dlm
                WHERE  ssot__Id__c = :profileId
                LIMIT  1
            ];

            if (uniRecs.isEmpty()) {
                result.error = 'Perfil con ID ' + profileId + ' no encontrado en Data Cloud.';
                result.fromDataCloud = false;
                return result;
            }

            UnifiedssotIndividualCid__dlm u = uniRecs[0];
            String partyId = u.ssot__PartyId__c;
            String safeProfileId = String.escapeSingleQuotes(profileId);

            result.fields.add(makeField('ID Unificado',        'ssot__Id__c',              u.ssot__Id__c,        'id'));
            result.fields.add(makeField('Nombre',              'ssot__FirstName__c',        u.ssot__FirstName__c, 'text'));
            result.fields.add(makeField('Apellido',            'ssot__LastName__c',         u.ssot__LastName__c,  'text'));
            result.fields.add(makeField('Nombre Completo',     'ssot__PersonName__c',       u.ssot__PersonName__c,'text'));
            result.fields.add(makeField('Fecha de Nacimiento', 'ssot__BirthDate__c',
                u.ssot__BirthDate__c != null ? String.valueOf(u.ssot__BirthDate__c) : null, 'date'));
            result.fields.add(makeField('Genero',              'ssot__GenderId__c',         u.ssot__GenderId__c,  'text'));
            result.fields.add(makeField('Saludo',              'ssot__Salutation__c',       u.ssot__Salutation__c,'text'));
            result.fields.add(makeField('Titulo',              'ssot__TitleName__c',        u.ssot__TitleName__c, 'text'));
            result.fields.add(makeField('Party ID',            'ssot__PartyId__c',          u.ssot__PartyId__c,   'id'));
            result.fields.add(makeField('Cuenta Principal',    'ssot__PrimaryAccountId__c', u.ssot__PrimaryAccountId__c, 'id'));
            result.fields.add(makeField('ID Externo',          'ssot__ExternalRecordId__c', u.ssot__ExternalRecordId__c, 'text'));
            result.fields.add(makeField('Fuente Externa',      'ssot__ExternalSourceId__c', u.ssot__ExternalSourceId__c, 'text'));
            result.fields.add(makeField('Creado',              'ssot__CreatedDate__c',
                u.ssot__CreatedDate__c != null ? String.valueOf(u.ssot__CreatedDate__c) : null, 'datetime'));
            result.fields.add(makeField('Ultima Modificacion', 'ssot__LastModifiedDate__c',
                u.ssot__LastModifiedDate__c != null ? String.valueOf(u.ssot__LastModifiedDate__c) : null, 'datetime'));

            // 5. Ordenes de Venta: ssot__SalesOrder__dlm via partyId
            if (String.isNotBlank(partyId)) {
                try {
                    List<List<DCFieldDTO>> orderRecs = new List<List<DCFieldDTO>>();
                    for (SObject ord : Database.query(
                        'SELECT ssot__OrderNumber__c, ssot__Name__c, ssot__GrandTotalAmount__c, ' +
                        'ssot__SalesOrderStatus__c, ssot__CurrencyCode__c, ' +
                        'ssot__OrderStartDate__c, ssot__SalesChannelId__c, ssot__CreatedDate__c ' +
                        'FROM ssot__SalesOrder__dlm ' +
                        'WHERE ssot__SoldToCustomerId__c = \'' + String.escapeSingleQuotes(partyId) + '\' ' +
                        'ORDER BY ssot__CreatedDate__c DESC NULLS LAST LIMIT 5'
                    )) {
                        List<DCFieldDTO> row = new List<DCFieldDTO>();
                        Object n  = ord.get('ssot__OrderNumber__c');      if (n  != null) row.add(makeField('Numero',  'ssot__OrderNumber__c',      String.valueOf(n),  'text'));
                        Object nm = ord.get('ssot__Name__c');             if (nm != null) row.add(makeField('Nombre',  'ssot__Name__c',             String.valueOf(nm), 'text'));
                        Object t  = ord.get('ssot__GrandTotalAmount__c'); if (t  != null) row.add(makeField('Total',   'ssot__GrandTotalAmount__c', String.valueOf(t),  'currency'));
                        Object c  = ord.get('ssot__CurrencyCode__c');     if (c  != null) row.add(makeField('Moneda',  'ssot__CurrencyCode__c',     String.valueOf(c),  'text'));
                        Object st = ord.get('ssot__SalesOrderStatus__c'); if (st != null) row.add(makeField('Estado',  'ssot__SalesOrderStatus__c', String.valueOf(st), 'text'));
                        Object ch = ord.get('ssot__SalesChannelId__c');   if (ch != null) row.add(makeField('Canal',   'ssot__SalesChannelId__c',   String.valueOf(ch), 'text'));
                        Object dt = ord.get('ssot__OrderStartDate__c');   if (dt != null) row.add(makeField('Fecha',   'ssot__OrderStartDate__c',   String.valueOf(dt), 'datetime'));
                        if (!row.isEmpty()) orderRecs.add(row);
                    }
                    if (!orderRecs.isEmpty()) result.relatedObjects.add(makeRelated('ssot__SalesOrder__dlm', 'Ordenes de Venta', orderRecs));
                } catch (Exception orderEx) {
                    System.debug('SalesOrder DMO not available: ' + orderEx.getMessage());
                }
            }

            // 6. Email Engagement: ssot__EmailEngagement__dlm via partyId
            if (String.isNotBlank(partyId)) {
                try {
                    List<List<DCFieldDTO>> engRecs = new List<List<DCFieldDTO>>();
                    for (SObject eng : Database.query(
                        'SELECT ssot__EmailName__c, ssot__SubjectLineTxt__c, ' +
                        'ssot__EngagementChannelAction__c, ssot__EngagementChannel__c, ' +
                        'ssot__EngagementDateTm__c, ssot__EmailFromName__c, ssot__DeviceType__c ' +
                        'FROM ssot__EmailEngagement__dlm ' +
                        'WHERE ssot__IndividualId__c = \'' + String.escapeSingleQuotes(partyId) + '\' ' +
                        'ORDER BY ssot__EngagementDateTm__c DESC NULLS LAST LIMIT 5'
                    )) {
                        List<DCFieldDTO> row = new List<DCFieldDTO>();
                        Object en = eng.get('ssot__EmailName__c');               if (en != null) row.add(makeField('Email',       'ssot__EmailName__c',              String.valueOf(en), 'text'));
                        Object su = eng.get('ssot__SubjectLineTxt__c');          if (su != null) row.add(makeField('Asunto',       'ssot__SubjectLineTxt__c',         String.valueOf(su), 'text'));
                        Object ac = eng.get('ssot__EngagementChannelAction__c'); if (ac != null) row.add(makeField('Accion',       'ssot__EngagementChannelAction__c',String.valueOf(ac), 'text'));
                        Object ch = eng.get('ssot__EngagementChannel__c');       if (ch != null) row.add(makeField('Canal',        'ssot__EngagementChannel__c',      String.valueOf(ch), 'text'));
                        Object fr = eng.get('ssot__EmailFromName__c');           if (fr != null) row.add(makeField('De',           'ssot__EmailFromName__c',          String.valueOf(fr), 'text'));
                        Object dv = eng.get('ssot__DeviceType__c');              if (dv != null) row.add(makeField('Dispositivo',  'ssot__DeviceType__c',             String.valueOf(dv), 'text'));
                        Object dt = eng.get('ssot__EngagementDateTm__c');        if (dt != null) row.add(makeField('Fecha',        'ssot__EngagementDateTm__c',       String.valueOf(dt), 'datetime'));
                        if (!row.isEmpty()) engRecs.add(row);
                    }
                    if (!engRecs.isEmpty()) result.relatedObjects.add(makeRelated('ssot__EmailEngagement__dlm', 'Engagement de Email', engRecs));
                } catch (Exception engEx) {
                    System.debug('EmailEngagement DMO not available: ' + engEx.getMessage());
                }
            }

            // Limpiar campos nulos
            List<DCFieldDTO> cleanFields = new List<DCFieldDTO>();
            for (DCFieldDTO f : result.fields) {
                if (f.value != null && f.value != 'null' && String.isNotBlank(f.value)) cleanFields.add(f);
            }
            result.fields = cleanFields;

        } catch (Exception ex) {
            result.error = 'Error consultando Data Cloud: ' + ex.getMessage();
            result.fromDataCloud = false;
            System.debug('getDCProfile error: ' + ex.getMessage() + '\n' + ex.getStackTraceString());
        }
        return result;
    }

    // ── GET INSIGHTS ──────────────────────────────────────────────────────────

    @AuraEnabled(cacheable=false)
    public static InsightsDTO getInsights(String individualId) {
        InsightsDTO dto = new InsightsDTO();
        dto.nextBestActions  = new List<NextBestActionDTO>();
        dto.churnProbability = 9.0;
        dto.churnLabel       = 'Bajo';
        return dto;
    }

    // ── GET TIMELINE ──────────────────────────────────────────────────────────

    @AuraEnabled(cacheable=true)
    public static List<TimelineEventDTO> getTimeline(String individualId, Integer maxItems) {
        if (String.isBlank(individualId)) return new List<TimelineEventDTO>();
        Integer limitSize = (maxItems != null && maxItems > 0) ? maxItems : 20;
        return getTimelineDC(individualId, limitSize);
    }

    // Fuentes: ssot__Lead__dlm y ssot__Opportunity__dlm via ssot__AccountContact__dlm
    // Multiples fuentes conectadas via UnifiedLinkssotIndividualCid__dlm
    private static List<TimelineEventDTO> getTimelineDC(String profileId, Integer limitSize) {
        List<TimelineEventDTO> events = new List<TimelineEventDTO>();
        try {
            // Obtener todos los source record IDs desde las tablas de links
            List<SObject> indLinks = Database.query(
                'SELECT SourceRecordId__c FROM UnifiedLinkssotIndividualCid__dlm ' +
                'WHERE UnifiedRecordId__c = :profileId LIMIT 20'
            );
            Set<String> sourceIds = new Set<String>();
            for (SObject r : indLinks) {
                String sid = String.valueOf(r.get('SourceRecordId__c'));
                if (String.isNotBlank(sid) && sid != 'null') sourceIds.add(sid);
            }
            if (sourceIds.isEmpty()) return events;

            // Leads desde el DMO unificado
            try {
                for (SObject r : Database.query(
                    'SELECT ssot__Id__c, ssot__LeadStatusId__c, ssot__CompanyName__c, ssot__CreatedDate__c ' +
                    'FROM ssot__Lead__dlm WHERE ssot__Id__c IN :sourceIds ' +
                    'ORDER BY ssot__CreatedDate__c DESC NULLS LAST LIMIT ' + limitSize
                )) {
                    String status  = String.valueOf(r.get('ssot__LeadStatusId__c'));
                    String company = String.valueOf(r.get('ssot__CompanyName__c'));
                    events.add(makeTimelineEvent(
                        String.valueOf(r.get('ssot__Id__c')), 'lead',
                        'Lead: ' + (status  != null && status  != 'null' ? status  : 'Sin estado'),
                        (company != null && company != 'null') ? company : '',
                        'Data Cloud', String.valueOf(r.get('ssot__CreatedDate__c')), 'Lead'
                    ));
                }
            } catch (Exception exLead) {
                System.debug('getTimelineDC leads: ' + exLead.getMessage());
            }

            // Oportunidades: sourceIds -> ssot__AccountContact__dlm -> ssot__Opportunity__dlm
            try {
                List<SObject> acs = Database.query(
                    'SELECT ssot__AccountId__c FROM ssot__AccountContact__dlm ' +
                    'WHERE ssot__IndividualId__c IN :sourceIds LIMIT 50'
                );
                if (!acs.isEmpty()) {
                    Set<String> accountIds = new Set<String>();
                    for (SObject r : acs) {
                        String aid = String.valueOf(r.get('ssot__AccountId__c'));
                        if (String.isNotBlank(aid) && aid != 'null') accountIds.add(aid);
                    }
                    if (!accountIds.isEmpty()) {
                        for (SObject r : Database.query(
                            'SELECT ssot__Id__c, ssot__Name__c, ssot__TotalAmount__c, ' +
                            'ssot__CloseDate__c, ssot__IsWon__c, ssot__OpportunityStageId__c, ssot__CreatedDate__c ' +
                            'FROM ssot__Opportunity__dlm ' +
                            'WHERE ssot__CustomerAccountId__c IN :accountIds ' +
                            'ORDER BY ssot__CreatedDate__c DESC NULLS LAST LIMIT ' + limitSize
                        )) {
                            String nm    = String.valueOf(r.get('ssot__Name__c'));
                            String amt   = String.valueOf(r.get('ssot__TotalAmount__c'));
                            String stage = String.valueOf(r.get('ssot__OpportunityStageId__c'));
                            String oDate = String.valueOf(r.get('ssot__CloseDate__c'));
                            if (String.isBlank(oDate) || oDate == 'null')
                                oDate = String.valueOf(r.get('ssot__CreatedDate__c'));
                            Object isWonRaw = r.get('ssot__IsWon__c');
                            Boolean isWon = isWonRaw != null && (isWonRaw instanceof Boolean
                                ? (Boolean) isWonRaw : String.valueOf(isWonRaw).equalsIgnoreCase('true'));
                            String oppDesc = (nm != null && nm != 'null' ? nm : '')
                                + (amt != null && amt != 'null' && amt != ''
                                    ? ' - $' + formatCurrency(Decimal.valueOf(amt)) : '');
                            events.add(makeTimelineEvent(
                                String.valueOf(r.get('ssot__Id__c')),
                                isWon ? 'purchase' : 'opportunity',
                                'Oportunidad: ' + (stage != null && stage != 'null' ? stage : 'En curso'),
                                oppDesc, 'Data Cloud', oDate, isWon ? 'Ganada' : 'Oportunidad'
                            ));
                        }
                    }
                }
            } catch (Exception exOpp) {
                System.debug('getTimelineDC opps: ' + exOpp.getMessage());
            }

            events.sort(new TimelineEventComparator());
            if (events.size() > limitSize) {
                List<TimelineEventDTO> trimmed = new List<TimelineEventDTO>();
                for (Integer i = 0; i < limitSize; i++) trimmed.add(events[i]);
                events = trimmed;
            }
        } catch (Exception ex) {
            throw new AuraHandledException('Error obteniendo timeline DC: ' + ex.getMessage());
        }
        return events;
    }

    // ── GET SEGMENTS ──────────────────────────────────────────────────────────

    @AuraEnabled(cacheable=false)
    public static List<SegmentDTO> getSegments(String individualId) {
        return new List<SegmentDTO>();
    }

    // ── GET CONTACT POINTS ────────────────────────────────────────────────────
    // Fuente: Unified Link tables -> DMOs de contacto
    // Pattern: UnifiedRecordId__c = individualId, SourceRecordId__c = ssot__Id__c del DMO

    @AuraEnabled(cacheable=true)
    public static List<ContactPointDTO> getContactPoints(String unifiedId) {
        List<ContactPointDTO> points = new List<ContactPointDTO>();
        if (String.isBlank(unifiedId)) return points;

        try {
            String safeId = String.escapeSingleQuotes(unifiedId);

            // Emails
            // 1. Link table: UnifiedRecordId__c = unifiedId -> SourceRecordId__c + DataSource info
            List<SObject> emailLinks = Database.query(
                'SELECT SourceRecordId__c, ssot__DataSourceId__c, ssot__DataSourceObjectId__c ' +
                'FROM UnifiedLinkssotContactPointEmailCid__dlm ' +
                'WHERE UnifiedRecordId__c = \'' + safeId + '\' LIMIT 20'
            );
            if (!emailLinks.isEmpty()) {
                // Mapa: ssot__Id__c -> link record (para recuperar DataSource info)
                Map<String, SObject> linkByDmoId = new Map<String, SObject>();
                Set<String> emailDmoIds = new Set<String>();
                for (SObject lnk : emailLinks) {
                    String sid = String.valueOf(lnk.get('SourceRecordId__c'));
                    if (String.isNotBlank(sid) && sid != 'null') {
                        emailDmoIds.add(sid);
                        linkByDmoId.put(sid, lnk);
                    }
                }
                if (!emailDmoIds.isEmpty()) {
                    Boolean first = true;
                    // 2. DMO unificado: obtener la direccion de email
                    for (SObject cp : Database.query(
                        'SELECT ssot__Id__c, ssot__EmailAddress__c, ssot__LastModifiedDate__c ' +
                        'FROM UnifiedssotContactPointEmailCid__dlm ' +
                        'WHERE ssot__Id__c IN :emailDmoIds ' +
                        'ORDER BY ssot__LastModifiedDate__c DESC NULLS LAST LIMIT 20'
                    )) {
                        String cpId  = String.valueOf(cp.get('ssot__Id__c'));
                        String addr  = String.valueOf(cp.get('ssot__EmailAddress__c'));
                        if (String.isNotBlank(addr) && addr != 'null') {
                            ContactPointDTO dto = makeCPDto(cpId, 'Email', addr, 'Data Cloud', first);
                            // Agregar DataSource info desde el link
                            SObject lnk = linkByDmoId.get(cpId);
                            if (lnk != null) {
                                String dsId  = String.valueOf(lnk.get('ssot__DataSourceId__c'));
                                String dsoId = String.valueOf(lnk.get('ssot__DataSourceObjectId__c'));
                                dto.dataSourceId       = (String.isNotBlank(dsId)  && dsId  != 'null') ? dsId  : null;
                                dto.dataSourceObjectId = (String.isNotBlank(dsoId) && dsoId != 'null') ? dsoId : null;
                            }
                            points.add(dto);
                            first = false;
                        }
                    }
                }
            }
            // Telefonos
            try {
                // 1. Link table: SourceRecordId__c + DataSource info
                List<SObject> phoneLinks = Database.query(
                    'SELECT SourceRecordId__c, ssot__DataSourceId__c, ssot__DataSourceObjectId__c ' +
                    'FROM UnifiedLinkssotContactPointPhoneCid__dlm ' +
                    'WHERE UnifiedRecordId__c = \'' + safeId + '\' LIMIT 20'
                );
                if (!phoneLinks.isEmpty()) {
                    Map<String, SObject> phoneLinkByDmoId = new Map<String, SObject>();
                    Set<String> phoneDmoIds = new Set<String>();
                    for (SObject lnk : phoneLinks) {
                        String sid = String.valueOf(lnk.get('SourceRecordId__c'));
                        if (String.isNotBlank(sid) && sid != 'null') {
                            phoneDmoIds.add(sid);
                            phoneLinkByDmoId.put(sid, lnk);
                        }
                    }
                    if (!phoneDmoIds.isEmpty()) {
                        Boolean first = true;
                        // 2. DMO unificado: obtener el numero
                        for (SObject cp : Database.query(
                            'SELECT ssot__Id__c, ssot__TelephoneNumber__c, ssot__FormattedE164PhoneNumber__c ' +
                            'FROM UnifiedssotContactPointPhoneCid__dlm ' +
                            'WHERE ssot__Id__c IN :phoneDmoIds LIMIT 20'
                        )) {
                            String cpId = String.valueOf(cp.get('ssot__Id__c'));
                            String num  = String.valueOf(cp.get('ssot__FormattedE164PhoneNumber__c'));
                            if (String.isBlank(num) || num == 'null')
                                num = String.valueOf(cp.get('ssot__TelephoneNumber__c'));
                            if (String.isNotBlank(num) && num != 'null') {
                                ContactPointDTO dto = makeCPDto(cpId, 'Telefono', num, 'Data Cloud', first);
                                SObject lnk = phoneLinkByDmoId.get(cpId);
                                if (lnk != null) {
                                    String dsId  = String.valueOf(lnk.get('ssot__DataSourceId__c'));
                                    String dsoId = String.valueOf(lnk.get('ssot__DataSourceObjectId__c'));
                                    dto.dataSourceId       = (String.isNotBlank(dsId)  && dsId  != 'null') ? dsId  : null;
                                    dto.dataSourceObjectId = (String.isNotBlank(dsoId) && dsoId != 'null') ? dsoId : null;
                                }
                                points.add(dto);
                                first = false;
                            }
                        }
                    }
                }
            } catch (Exception phoneEx) {
                System.debug('Phone DMO not available: ' + phoneEx.getMessage());
            }

            // Direcciones
            try {
                // 1. Link table: SourceRecordId__c + DataSource info
                List<SObject> addrLinks = Database.query(
                    'SELECT SourceRecordId__c, ssot__DataSourceId__c, ssot__DataSourceObjectId__c ' +
                    'FROM UnifiedLinkssotContactPointAddressCid__dlm ' +
                    'WHERE UnifiedRecordId__c = \'' + safeId + '\' LIMIT 20'
                );
                if (!addrLinks.isEmpty()) {
                    Map<String, SObject> addrLinkByDmoId = new Map<String, SObject>();
                    Set<String> addrDmoIds = new Set<String>();
                    for (SObject lnk : addrLinks) {
                        String sid = String.valueOf(lnk.get('SourceRecordId__c'));
                        if (String.isNotBlank(sid) && sid != 'null') {
                            addrDmoIds.add(sid);
                            addrLinkByDmoId.put(sid, lnk);
                        }
                    }
                    if (!addrDmoIds.isEmpty()) {
                        Boolean first = true;
                        // 2. DMO unificado: obtener la direccion
                        for (SObject cp : Database.query(
                            'SELECT ssot__Id__c, ssot__AddressLine1__c, ssot__CityName__c, ' +
                            'ssot__StateProvinceCode__c, ssot__PostalCodeText__c, ssot__CountryName__c ' +
                            'FROM UnifiedssotContactPointAddressCid__dlm ' +
                            'WHERE ssot__Id__c IN :addrDmoIds LIMIT 20'
                        )) {
                            String cpId = String.valueOf(cp.get('ssot__Id__c'));
                            String addr = buildAddress(
                                String.valueOf(cp.get('ssot__AddressLine1__c')),
                                String.valueOf(cp.get('ssot__CityName__c')),
                                String.valueOf(cp.get('ssot__StateProvinceCode__c')),
                                String.valueOf(cp.get('ssot__PostalCodeText__c')),
                                String.valueOf(cp.get('ssot__CountryName__c'))
                            );
                            if (String.isNotBlank(addr)) {
                                ContactPointDTO dto = makeCPDto(cpId, 'Direccion', addr, 'Data Cloud', first);
                                SObject lnk = addrLinkByDmoId.get(cpId);
                                if (lnk != null) {
                                    String dsId  = String.valueOf(lnk.get('ssot__DataSourceId__c'));
                                    String dsoId = String.valueOf(lnk.get('ssot__DataSourceObjectId__c'));
                                    dto.dataSourceId       = (String.isNotBlank(dsId)  && dsId  != 'null') ? dsId  : null;
                                    dto.dataSourceObjectId = (String.isNotBlank(dsoId) && dsoId != 'null') ? dsoId : null;
                                }
                                points.add(dto);
                                first = false;
                            }
                        }
                    }
                }
            } catch (Exception addrEx) {
                System.debug('Address DMO not available: ' + addrEx.getMessage());
            }

        } catch (Exception ex) {
            throw new AuraHandledException('Error obteniendo contact points: ' + ex.getMessage());
        }
        return points;
    }

    // ── PRIVATE HELPERS ───────────────────────────────────────────────────────

    private static DCFieldDTO makeField(String label, String apiName, String value, String type) {
        DCFieldDTO f = new DCFieldDTO();
        f.label   = label;
        f.apiName = apiName;
        f.value   = value;
        f.type    = type;
        return f;
    }

    private static DCRelatedDTO makeRelated(String objName, String objLabel, List<List<DCFieldDTO>> records) {
        DCRelatedDTO r = new DCRelatedDTO();
        r.objectName  = objName;
        r.objectLabel = objLabel;
        r.records     = records;
        return r;
    }

    private static ContactPointDTO makeCPDto(String id, String type, String value,
                                              String source, Boolean isPrimary) {
        ContactPointDTO dto = new ContactPointDTO();
        dto.id        = id;
        dto.type      = type;
        dto.value     = value;
        dto.source    = source;
        dto.isPrimary = isPrimary;
        return dto;
    }

    private static TimelineEventDTO makeTimelineEvent(String id, String type, String title,
                                                       String descText, String channel,
                                                       String dateStr, String tag) {
        TimelineEventDTO e = new TimelineEventDTO();
        e.id          = id;
        e.type        = type;
        e.title       = title;
        e.description = descText;
        e.channel     = channel;
        e.eventDate   = dateStr;
        e.tag         = tag;
        return e;
    }

    private static String buildInitials(String firstName, String lastName) {
        String f = String.isNotBlank(firstName) ? firstName.substring(0, 1).toUpperCase() : '';
        String l = String.isNotBlank(lastName)  ? lastName.substring(0, 1).toUpperCase()  : '';
        return f + l;
    }

    private static String formatCurrency(Decimal amount) {
        if (amount == null) return '0';
        return String.valueOf(amount.setScale(0));
    }

    private static String buildAddress(String line1, String city, String state,
                                        String zip, String country) {
        List<String> parts = new List<String>();
        if (String.isNotBlank(line1)   && line1   != 'null') parts.add(line1);
        if (String.isNotBlank(city)    && city    != 'null') parts.add(city);
        if (String.isNotBlank(state)   && state   != 'null') parts.add(state);
        if (String.isNotBlank(zip)     && zip     != 'null') parts.add(zip);
        if (String.isNotBlank(country) && country != 'null') parts.add(country);
        return String.join(parts, ', ');
    }

    private class TimelineEventComparator implements Comparator<TimelineEventDTO> {
        public Integer compare(TimelineEventDTO a, TimelineEventDTO b) {
            if (a.eventDate == null && b.eventDate == null) return 0;
            if (a.eventDate == null) return 1;
            if (b.eventDate == null) return -1;
            return b.eventDate.compareTo(a.eventDate);
        }
    }
}