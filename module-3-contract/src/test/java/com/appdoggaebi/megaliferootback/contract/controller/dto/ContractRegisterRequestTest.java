package com.appdoggaebi.megaliferootback.contract.controller.dto;

import com.appdoggaebi.megaliferootback.contract.controller.ContractController;
import com.appdoggaebi.megaliferootback.contract.controller.docs.ContractApi;
import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractMaster;
import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractMasterGa;
import com.fasterxml.jackson.core.JsonProcessingException;
import com.fasterxml.jackson.databind.ObjectMapper;
import jakarta.validation.Valid;
import jakarta.validation.Validation;
import jakarta.validation.Validator;
import org.junit.jupiter.api.Test;
import org.springframework.web.bind.annotation.RequestBody;

import java.lang.reflect.Field;
import java.lang.reflect.Method;
import java.lang.reflect.Modifier;
import java.lang.reflect.Parameter;
import java.lang.reflect.RecordComponent;
import java.util.Arrays;
import java.util.Map;
import java.util.Set;
import java.util.TreeSet;
import java.util.stream.Collectors;

import static org.assertj.core.api.Assertions.assertThat;

class ContractRegisterRequestTest {

    private static final ObjectMapper OBJECT_MAPPER = new ObjectMapper();
    private static final Validator VALIDATOR = Validation.buildDefaultValidatorFactory().getValidator();

    @Test
    void mapsContractRegisterJsonToEntity() {
        ContractRegisterRequest request = read("""
                {
                  "insuranceCompanyCode": "ISR1001",
                  "policyNumber": "POL123",
                  "contractDate": "20260101",
                  "status": "정상",
                  "firstPremium": 100000,
                  "collectionEmployeeCode": "E0001",
                  "contractorName": "계약자"
                }
                """, ContractRegisterRequest.class);

        ContractMaster entity = request.toEntity();

        assertThat(entity.getInsuranceCompanyCode()).isEqualTo("ISR1001");
        assertThat(entity.getPolicyNumber()).isEqualTo("POL123");
        assertThat(entity.getContractDate()).isEqualTo("20260101");
        assertThat(entity.getStatus()).isEqualTo("정상");
        assertThat(entity.getFirstPremium()).isEqualTo(100000L);
        assertThat(entity.getCollectionEmployeeCode()).isEqualTo("E0001");
        assertThat(entity.getContractorName()).isEqualTo("계약자");
    }

    @Test
    void validatesContractRegisterRequiredEntityIdFields() {
        ContractRegisterRequest request = read("""
                {"policyNumber": "POL123"}
                """, ContractRegisterRequest.class);

        assertThat(VALIDATOR.validate(request))
                .extracting(violation -> violation.getPropertyPath().toString())
                .containsExactly("insuranceCompanyCode");
    }

    @Test
    void mapsGaRegisterJsonToEntityIncludingLegacyCapitalizedFields() {
        ContractGaRegisterRequest request = read("""
                {
                  "contractCode": 10,
                  "policyNumber": "POL-GA",
                  "partnerCompany": "ISR1001",
                  "rate": 7,
                  "dateValue": "20260101",
                  "installment": 3,
                  "familyYn": "Y",
                  "amount": 12345,
                  "contract": "이관",
                  "insuredBirthDate": "19900101",
                  "registerDate": "20260102"
                }
                """, ContractGaRegisterRequest.class);

        ContractMasterGa entity = request.toEntity();

        assertThat(entity.getContractCode()).isEqualTo(10);
        assertThat(entity.getPolicyNumber()).isEqualTo("POL-GA");
        assertThat(entity.getPartnerCompany()).isEqualTo("ISR1001");
        assertThat(entity.getRate()).isEqualTo(7);
        assertThat(entity.getDateValue()).isEqualTo("20260101");
        assertThat(entity.getInstallment()).isEqualTo(3);
        assertThat(entity.getFamilyYn()).isEqualTo("Y");
        assertThat(entity.getAmount()).isEqualTo(12345L);
        assertThat(entity.getContract()).isEqualTo("이관");
        assertThat(entity.getInsuredBirthDate()).isEqualTo("19900101");
        assertThat(entity.getRegisterDate()).isEqualTo("20260102");
    }

    @Test
    void validatesGaRegisterRequiredEntityIdField() {
        ContractGaRegisterRequest request = read("""
                {"policyNumber": "POL-GA"}
                """, ContractGaRegisterRequest.class);

        assertThat(VALIDATOR.validate(request))
                .extracting(violation -> violation.getPropertyPath().toString())
                .containsExactly("contractCode");
    }

    @Test
    void requestDtosCoverAllEntityFieldsWithFrontendFriendlyNames() {
        assertRecordCoversEntityFields(
                ContractRegisterRequest.class,
                ContractMaster.class,
                Map.of("Status", "status")
        );
        assertRecordCoversEntityFields(
                ContractGaRegisterRequest.class,
                ContractMasterGa.class,
                Map.of(
                        "Rate", "rate",
                        "DateValue", "dateValue",
                        "Installment", "installment",
                        "FamilyYn", "familyYn",
                        "DateValue2", "dateValue2",
                        "Amount", "amount",
                        "Contract", "contract",
                        "InsuredBirthDate", "insuredBirthDate",
                        "RegisterDate", "registerDate"
                )
        );
    }

    @Test
    void controllerRegisterEndpointsUseValidRequestDtoBodies() throws NoSuchMethodException {
        assertRequestBody(ContractController.class, "registerContract", ContractRegisterRequest.class);
        assertRequestBody(ContractApi.class, "registerContract", ContractRegisterRequest.class);
        assertRequestBody(ContractController.class, "registerContractGa", ContractGaRegisterRequest.class);
        assertRequestBody(ContractApi.class, "registerContractGa", ContractGaRegisterRequest.class);
    }

    private static void assertRequestBody(
            Class<?> owner,
            String methodName,
            Class<?> requestType
    ) throws NoSuchMethodException {
        Method method = owner.getMethod(methodName, requestType);
        Parameter parameter = method.getParameters()[0];

        assertThat(parameter.getType()).isEqualTo(requestType);
        assertThat(parameter.getType()).isNotIn(ContractMaster.class, ContractMasterGa.class, Map.class, Object.class);
        if (owner == ContractController.class) {
            assertThat(parameter.isAnnotationPresent(RequestBody.class)).isTrue();
            assertThat(parameter.isAnnotationPresent(Valid.class)).isTrue();
        }
    }

    private static void assertRecordCoversEntityFields(
            Class<?> recordType,
            Class<?> entityType,
            Map<String, String> legacyFieldAliases
    ) {
        Set<String> componentNames = Arrays.stream(recordType.getRecordComponents())
                .map(RecordComponent::getName)
                .collect(Collectors.toSet());
        Set<String> missingComponents = Arrays.stream(entityType.getDeclaredFields())
                .filter(field -> !Modifier.isStatic(field.getModifiers()))
                .map(Field::getName)
                .map(fieldName -> legacyFieldAliases.getOrDefault(fieldName, fieldName))
                .filter(fieldName -> !componentNames.contains(fieldName))
                .collect(Collectors.toCollection(TreeSet::new));

        assertThat(componentNames).allMatch(name -> !Character.isUpperCase(name.charAt(0)));
        assertThat(missingComponents).isEmpty();
    }

    private static <T> T read(String json, Class<T> type) {
        try {
            return OBJECT_MAPPER.readValue(json, type);
        } catch (JsonProcessingException e) {
            throw new AssertionError("Failed to deserialize test value", e);
        }
    }
}
