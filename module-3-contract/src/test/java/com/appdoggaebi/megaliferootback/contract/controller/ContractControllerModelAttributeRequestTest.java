package com.appdoggaebi.megaliferootback.contract.controller;

import com.appdoggaebi.megaliferootback.contract.controller.docs.ContractApi;
import com.appdoggaebi.megaliferootback.contract.controller.request.businessunit.BusinessUnit0ContractsGaRequest;
import com.appdoggaebi.megaliferootback.contract.controller.request.collectiontransfer.CollectionTransfer0Request;
import com.appdoggaebi.megaliferootback.contract.controller.request.hq.Hq0NewContractClosingRequest;
import com.appdoggaebi.megaliferootback.contract.controller.request.hq.Hq1ContractsRequest;
import com.appdoggaebi.megaliferootback.contract.controller.request.hq.Hq2OverdueLapsedRequest;
import com.appdoggaebi.megaliferootback.contract.controller.request.hq.Hq3CollectionsRequest;
import com.appdoggaebi.megaliferootback.contract.controller.request.hq.Hq5RetentionRateRequest;
import com.appdoggaebi.megaliferootback.contract.controller.request.hq.Hq6RetentionRateHighRequest;
import com.appdoggaebi.megaliferootback.contract.controller.request.insurancecompare.InsuranceCompare0InsuranceComparisonRequest;
import com.appdoggaebi.megaliferootback.contract.controller.request.internal.CollectionMastersRequest;
import com.appdoggaebi.megaliferootback.contract.domain.response.ResponseCollectionInfoPage;
import com.appdoggaebi.megaliferootback.contract.domain.response.ResponseCollectionTransferPage;
import com.appdoggaebi.megaliferootback.contract.domain.response.ResponseContractMasterGaPage;
import com.appdoggaebi.megaliferootback.contract.domain.response.ResponseContractMasterPage;
import com.appdoggaebi.megaliferootback.contract.domain.response.ResponseContractSGMasterPage;
import com.appdoggaebi.megaliferootback.contract.domain.response.ResponseInsuranceComparisonPage;
import com.appdoggaebi.megaliferootback.contract.domain.response.ResponseOverdueLapsedPage;
import com.appdoggaebi.megaliferootback.contract.domain.response.ResponseRetentionRatePage;
import com.appdoggaebi.megaliferootback.contract.service.CollectionService;
import com.appdoggaebi.megaliferootback.contract.service.ContractClosingService;
import com.appdoggaebi.megaliferootback.contract.service.ContractService;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.core.annotation.AnnotationUtils;
import org.springframework.data.domain.Pageable;
import org.springframework.data.web.PageableHandlerMethodArgumentResolver;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;
import org.springframework.web.bind.annotation.ModelAttribute;
import org.springframework.web.bind.annotation.RequestParam;

import java.lang.reflect.Method;
import java.lang.reflect.Parameter;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

class ContractControllerModelAttributeRequestTest {

    private ContractService contractService;
    private ContractClosingService contractClosingService;
    private CollectionService collectionService;
    private MockMvc mockMvc;

    @BeforeEach
    void setUp() {
        contractService = mock(ContractService.class);
        contractClosingService = mock(ContractClosingService.class);
        collectionService = mock(CollectionService.class);
        mockMvc = MockMvcBuilders
                .standaloneSetup(new ContractController(contractService, contractClosingService, collectionService))
                .setCustomArgumentResolvers(new PageableHandlerMethodArgumentResolver())
                .build();
    }

    @Test
    void getHandlersWithFiveOrMoreQueryParametersUseModelAttributeRequestObjects() throws NoSuchMethodException {
        assertControllerAndDocsMethod("getNewContractClosing", Hq0NewContractClosingRequest.class, Pageable.class);
        assertControllerAndDocsMethod("getContracts", Hq1ContractsRequest.class, Pageable.class);
        assertControllerAndDocsMethod("getOverdueLapsed", Hq2OverdueLapsedRequest.class);
        assertControllerAndDocsMethod("getCollections", Hq3CollectionsRequest.class, Pageable.class);
        assertControllerAndDocsMethod("getRetentionRate", Hq5RetentionRateRequest.class);
        assertControllerAndDocsMethod("getRetentionRateHigh", Hq6RetentionRateHighRequest.class);
        assertControllerAndDocsMethod("getContractsGa", BusinessUnit0ContractsGaRequest.class, Pageable.class);
        assertControllerAndDocsMethod("getInsuranceComparison", InsuranceCompare0InsuranceComparisonRequest.class);
        assertControllerAndDocsMethod("getCollectionTransfer", CollectionTransfer0Request.class);
        assertControllerAndDocsMethod("getCollectionMasters", CollectionMastersRequest.class, Pageable.class);
    }

    @Test
    void getNewContractClosingBindsNullableQueryParametersToRequestObject() throws Exception {
        ResponseContractMasterPage response = new ResponseContractMasterPage();
        when(contractClosingService.searchNewContractClosingResponse(
                any(), any(), any(), any(), any(), any(), any(), any(), any(), any(), any(), any(), any(), any(), any()))
                .thenReturn(response);

        mockMvc.perform(get("/api/v1/contract/closing/new-contract")
                        .queryParam("insuranceCompanyCode", "INS")
                        .queryParam("contractDateFrom", "20260101")
                        .queryParam("contractDateTo", "20260131")
                        .queryParam("contractStatus", "NORMAL")
                        .queryParam("collectionStatus", "PAID")
                        .queryParam("recruitEmployeeCode", "RECRUIT")
                        .queryParam("collectionEmployeeCode", "COLLECT")
                        .queryParam("contractType", "LONG")
                        .queryParam("insuranceTypeCode", "LIFE")
                        .queryParam("policyNumber", "POL")
                        .queryParam("contractorName", "계약자")
                        .queryParam("insuredName", "피보험자")
                        .queryParam("storeCode", "STORE")
                        .queryParam("managementMode", "HQ")
                        .queryParam("page", "1")
                        .queryParam("size", "25"))
                .andExpect(status().isOk());

        verify(contractClosingService).searchNewContractClosingResponse(
                eq("INS"), eq("20260101"), eq("20260131"),
                eq("NORMAL"), eq("PAID"),
                eq("RECRUIT"), eq("COLLECT"),
                eq("LONG"), eq("LIFE"),
                eq("POL"), eq("계약자"), eq("피보험자"),
                eq("STORE"), eq("HQ"), any(Pageable.class));
    }

    @Test
    void getContractsPreservesDefaultFalseBooleanAndNullableParameters() throws Exception {
        ResponseContractMasterPage response = new ResponseContractMasterPage();
        when(contractService.searchContractsResponse(
                any(), any(), any(), any(), any(), any(), any(), any(), any(), any(), any(), any(),
                any(), any(), any(), any(), any(), any(), any(), any(), eq(false), any()))
                .thenReturn(response);

        mockMvc.perform(get("/api/v1/contract/contracts")
                        .queryParam("insuranceCompanyCode", "INS"))
                .andExpect(status().isOk());

        verify(contractService).searchContractsResponse(
                eq("INS"), eq(null),
                eq(null), eq(null),
                eq(null), eq(null), eq(null),
                eq(null), eq(null),
                eq(null), eq(null), eq(null),
                eq(null), eq(null), eq(null),
                eq(null), eq(null), eq(null),
                eq(null), eq(null), eq(false), any(Pageable.class));
    }

    @Test
    void getContractsGaBindsBooleanQueryValuesAndAllStringFilters() throws Exception {
        ResponseContractMasterGaPage response = new ResponseContractMasterGaPage();
        when(contractService.searchContractsGaResponse(
                any(), any(), any(), any(), any(), any(), any(), any(), any(), any(), any(), any(),
                any(), any(), any(), eq(true), eq(true), any(), any(), any(), any(), any(), any(), any()))
                .thenReturn(response);

        mockMvc.perform(get("/api/v1/contract/contracts/ga")
                        .queryParam("partnerCompany", "GA")
                        .queryParam("policyNumber", "POL-GA")
                        .queryParam("contractDateFrom", "20260101")
                        .queryParam("contractDateTo", "20260131")
                        .queryParam("contractStatus", "NORMAL")
                        .queryParam("contractor", "계약자")
                        .queryParam("insured", "피보험자")
                        .queryParam("recruitEmployeeCode", "RECRUIT")
                        .queryParam("collectionEmployeeCode", "COLLECT")
                        .queryParam("contractType", "SIMPLE")
                        .queryParam("insuranceTypeCode", "LIFE")
                        .queryParam("productCategory", "CATEGORY")
                        .queryParam("storeCode", "STORE")
                        .queryParam("paymentMethod", "CARD")
                        .queryParam("managementMode", "ORG")
                        .queryParam("collectionStatus", "PAID")
                        .queryParam("includeClosedDismissed", "true")
                        .queryParam("simpleRegistrationOnly", "true")
                        .queryParam("productName", "상품")
                        .queryParam("productCode", "PROD")
                        .queryParam("contractorPhone", "010")
                        .queryParam("birthDate", "19900101")
                        .queryParam("recruitEmployeeName", "모집")
                        .queryParam("collectionEmployeeName", "수금"))
                .andExpect(status().isOk());

        verify(contractService).searchContractsGaResponse(
                eq("GA"), eq("POL-GA"),
                eq("20260101"), eq("20260131"),
                eq("NORMAL"), eq("계약자"), eq("피보험자"),
                eq("RECRUIT"), eq("COLLECT"),
                eq("SIMPLE"), eq("LIFE"), eq("CATEGORY"),
                eq("STORE"), eq("CARD"), eq("ORG"),
                eq(true), eq(true),
                eq("상품"), eq("PROD"), eq("010"), eq("19900101"),
                eq("모집"), eq("수금"), any(Pageable.class));
    }

    @Test
    void getCollectionMastersKeepsPageableSeparateFromRequestObject() throws Exception {
        ResponseContractSGMasterPage response = new ResponseContractSGMasterPage();
        when(collectionService.searchCollectionMastersResponse(
                any(), any(), any(), any(), any(), any(), any()))
                .thenReturn(response);

        mockMvc.perform(get("/api/v1/contract/collections/masters")
                        .queryParam("insuranceCompanyCode", "INS")
                        .queryParam("policyNumber", "POL")
                        .queryParam("contractorName", "계약자")
                        .queryParam("contractStatus", "NORMAL")
                        .queryParam("dateFrom", "20260101")
                        .queryParam("dateTo", "20260131")
                        .queryParam("page", "2")
                        .queryParam("size", "30"))
                .andExpect(status().isOk());

        verify(collectionService).searchCollectionMastersResponse(
                eq("INS"), eq("POL"),
                eq("계약자"), eq("NORMAL"),
                eq("20260101"), eq("20260131"),
                any(Pageable.class));
    }

    @Test
    void remainingModelAttributeEndpointsBindRequestFieldsToServiceCalls() throws Exception {
        when(contractService.searchOverdueLapsedResponse(
                any(), any(), any(), any(), any(), any(), any(), any(), any(), any(), any(), any(), any(), any(), any()))
                .thenReturn(new ResponseOverdueLapsedPage());
        when(collectionService.searchCollectionsResponse(
                any(), any(), any(), any(), any(), any(), any(), any(), any(), any(), any(), any()))
                .thenReturn(new ResponseCollectionInfoPage());
        when(contractService.searchRetentionRateResponse(
                any(), any(), any(), any(), any(), any(), any(), any(), any()))
                .thenReturn(new ResponseRetentionRatePage());
        when(contractService.searchRetentionRateHighResponse(
                any(), any(), any(), any(), any(), any(), any(), any(), any()))
                .thenReturn(new ResponseRetentionRatePage());
        when(contractService.searchInsuranceComparisonResponse(
                any(), any(), any(), any(), any(), any(), any()))
                .thenReturn(new ResponseInsuranceComparisonPage());
        when(contractService.searchCollectionTransferResponse(
                any(), any(), any(), any(), any(), any(), any(), any()))
                .thenReturn(new ResponseCollectionTransferPage());

        mockMvc.perform(get("/api/v1/contract/overdue-lapsed")
                        .queryParam("storeCode", "STORE")
                        .queryParam("insuranceTypeCode", "TYPE")
                        .queryParam("insuranceCompanyCode", "INS")
                        .queryParam("collectionStatus", "OVERDUE")
                        .queryParam("employeeCode", "EMP")
                        .queryParam("policyNumber", "POL")
                        .queryParam("contractMonthFrom", "202601")
                        .queryParam("contractMonthTo", "202602")
                        .queryParam("lastPaymentMonthFrom", "202603")
                        .queryParam("lastPaymentMonthTo", "202604")
                        .queryParam("contractorName", "계약자")
                        .queryParam("insuredName", "피보험자")
                        .queryParam("productCategory", "CATEGORY")
                        .queryParam("installmentFrom", "1")
                        .queryParam("installmentTo", "12"))
                .andExpect(status().isOk());
        mockMvc.perform(get("/api/v1/contract/collections")
                        .queryParam("storeCode", "STORE")
                        .queryParam("lastPaymentMonth", "202601")
                        .queryParam("insuranceTypeCode", "TYPE")
                        .queryParam("insuranceCompanyCode", "INS")
                        .queryParam("policyNumber", "POL")
                        .queryParam("contractStatus", "NORMAL")
                        .queryParam("contractorName", "계약자")
                        .queryParam("insuredName", "피보험자")
                        .queryParam("recruitEmployeeCode", "RECRUIT")
                        .queryParam("collectionEmployeeCode", "COLLECT")
                        .queryParam("managementMode", "HQ"))
                .andExpect(status().isOk());
        mockMvc.perform(get("/api/v1/contract/retention-rate")
                        .queryParam("storeCode", "STORE")
                        .queryParam("employeeCode", "EMP")
                        .queryParam("employeeName", "FP")
                        .queryParam("calculationMonth", "202601")
                        .queryParam("insuranceCompanyCode", "INS")
                        .queryParam("insuranceTypeCode", "TYPE")
                        .queryParam("employmentStatus", "ACTIVE")
                        .queryParam("personnelAttentionStatus", "WATCH")
                        .queryParam("searchCriteria", "ALL"))
                .andExpect(status().isOk());
        mockMvc.perform(get("/api/v1/contract/retention-rate-high")
                        .queryParam("storeCode", "STORE-H")
                        .queryParam("employeeCode", "EMP-H")
                        .queryParam("employeeName", "FP-H")
                        .queryParam("calculationMonth", "202602")
                        .queryParam("insuranceCompanyCode", "INS-H")
                        .queryParam("insuranceTypeCode", "TYPE-H")
                        .queryParam("employmentStatus", "ACTIVE-H")
                        .queryParam("personnelAttentionStatus", "WATCH-H")
                        .queryParam("searchCriteria", "HIGH"))
                .andExpect(status().isOk());
        mockMvc.perform(get("/api/v1/contract/insurance-comparison")
                        .queryParam("startDate", "20260101")
                        .queryParam("endDate", "20260131")
                        .queryParam("insuranceCompanyCode", "INS")
                        .queryParam("contractorName", "계약자")
                        .queryParam("productName", "상품")
                        .queryParam("storeCode", "STORE")
                        .queryParam("employeeCode", "EMP"))
                .andExpect(status().isOk());
        mockMvc.perform(get("/api/v1/contract/collection-transfer")
                        .queryParam("storeCode", "STORE")
                        .queryParam("transferDateFrom", "20260101")
                        .queryParam("transferDateTo", "20260131")
                        .queryParam("sentEmployeeCode", "SENT")
                        .queryParam("receivedEmployeeCode", "RECEIVED")
                        .queryParam("transferType", "TYPE")
                        .queryParam("transferReason", "REASON")
                        .queryParam("orgCriteria", "ORG"))
                .andExpect(status().isOk());

        verify(contractService).searchOverdueLapsedResponse(
                eq("STORE"), eq("TYPE"), eq("INS"), eq("OVERDUE"),
                eq("EMP"), eq("POL"),
                eq("202601"), eq("202602"),
                eq("202603"), eq("202604"),
                eq("계약자"), eq("피보험자"),
                eq("CATEGORY"), eq("1"), eq("12"));
        verify(collectionService).searchCollectionsResponse(
                eq("STORE"), eq("202601"), eq("TYPE"), eq("INS"),
                eq("POL"), eq("NORMAL"),
                eq("계약자"), eq("피보험자"),
                eq("RECRUIT"), eq("COLLECT"),
                eq("HQ"), any(Pageable.class));
        verify(contractService).searchRetentionRateResponse(
                eq("STORE"), eq("EMP"), eq("FP"),
                eq("202601"), eq("INS"), eq("TYPE"),
                eq("ACTIVE"), eq("WATCH"), eq("ALL"));
        verify(contractService).searchRetentionRateHighResponse(
                eq("STORE-H"), eq("EMP-H"), eq("FP-H"),
                eq("202602"), eq("INS-H"), eq("TYPE-H"),
                eq("ACTIVE-H"), eq("WATCH-H"), eq("HIGH"));
        verify(contractService).searchInsuranceComparisonResponse(
                eq("20260101"), eq("20260131"), eq("INS"),
                eq("계약자"), eq("상품"),
                eq("STORE"), eq("EMP"));
        verify(contractService).searchCollectionTransferResponse(
                eq("STORE"), eq("20260101"), eq("20260131"),
                eq("SENT"), eq("RECEIVED"),
                eq("TYPE"), eq("REASON"), eq("ORG"));
    }

    private static void assertControllerAndDocsMethod(String methodName, Class<?> requestType, Class<?>... additionalTypes)
            throws NoSuchMethodException {
        Class<?>[] parameterTypes = new Class<?>[additionalTypes.length + 1];
        parameterTypes[0] = requestType;
        System.arraycopy(additionalTypes, 0, parameterTypes, 1, additionalTypes.length);

        Method controllerMethod = ContractController.class.getMethod(methodName, parameterTypes);
        Method docsMethod = ContractApi.class.getMethod(methodName, parameterTypes);
        Parameter requestParameter = controllerMethod.getParameters()[0];

        assertThat(docsMethod.getParameterTypes()).containsExactly(parameterTypes);
        assertThat(requestParameter.getType()).isEqualTo(requestType);
        assertThat(AnnotationUtils.findAnnotation(requestParameter, ModelAttribute.class)).isNotNull();
        assertThat(requestParameter.isAnnotationPresent(RequestParam.class)).isFalse();
        assertThat(requestType.getPackageName()).startsWith(
                "com.appdoggaebi.megaliferootback.contract.controller.request.");
    }
}
