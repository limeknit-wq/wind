package com.appdoggaebi.megaliferootback.commission.controller.dto;

import com.appdoggaebi.megaliferootback.commission.controller.CommissionController;
import com.appdoggaebi.megaliferootback.commission.controller.docs.CommissionApi;
import com.appdoggaebi.megaliferootback.commission.service.CommissionRegulationService;
import org.junit.jupiter.api.Test;

import java.lang.reflect.Method;
import java.lang.reflect.ParameterizedType;
import java.lang.reflect.Type;
import java.util.Map;

import static org.assertj.core.api.Assertions.assertThat;

class CommissionIncomeRuleApiContractTest {

    @Test
    void incomeRuleEndpointsExposeTypedRowsInsteadOfObjectOrMap() {
        assertResponseRowType(
                CommissionApi.class,
                "getConversionRegulation",
                CommissionIncomeConversionRuleResponse.class,
                String.class, String.class, String.class, String.class
        );
        assertResponseRowType(
                CommissionController.class,
                "getConversionRegulation",
                CommissionIncomeConversionRuleResponse.class,
                String.class, String.class, String.class, String.class
        );
        assertResponseRowType(
                CommissionRegulationService.class,
                "searchConversionRegulation",
                CommissionIncomeConversionRuleResponse.class,
                String.class, String.class, String.class, String.class
        );

        assertResponseRowType(
                CommissionApi.class,
                "getRefundRegulation",
                CommissionIncomeRefundRuleResponse.class,
                String.class, String.class, String.class, String.class
        );
        assertResponseRowType(
                CommissionController.class,
                "getRefundRegulation",
                CommissionIncomeRefundRuleResponse.class,
                String.class, String.class, String.class, String.class
        );
        assertResponseRowType(
                CommissionRegulationService.class,
                "searchRefundRegulation",
                CommissionIncomeRefundRuleResponse.class,
                String.class, String.class, String.class, String.class
        );

        assertResponseRowType(
                CommissionApi.class,
                "getPerformanceRegulation",
                CommissionIncomePerformanceRuleResponse.class,
                String.class, String.class, String.class
        );
        assertResponseRowType(
                CommissionController.class,
                "getPerformanceRegulation",
                CommissionIncomePerformanceRuleResponse.class,
                String.class, String.class, String.class
        );
        assertResponseRowType(
                CommissionRegulationService.class,
                "searchPerformanceRegulation",
                CommissionIncomePerformanceRuleResponse.class,
                String.class, String.class, String.class
        );

        assertResponseRowType(
                CommissionApi.class,
                "getRefundStandardRegulation",
                CommissionRefundStandardRowResponse.class,
                String.class, String.class, String.class, String.class
        );
        assertResponseRowType(
                CommissionController.class,
                "getRefundStandardRegulation",
                CommissionRefundStandardRowResponse.class,
                String.class, String.class, String.class, String.class
        );
        assertResponseRowType(
                CommissionRegulationService.class,
                "searchRefundStandardRegulation",
                CommissionRefundStandardRowResponse.class,
                String.class, String.class, String.class, String.class
        );
    }

    private static void assertResponseRowType(
            Class<?> owner,
            String methodName,
            Class<?> expectedRowType,
            Class<?>... parameterTypes
    ) {
        Type rowType = responsePayloadType(owner, methodName, parameterTypes);

        assertThat(rowType)
                .as("%s.%s response payload type", owner.getSimpleName(), methodName)
                .isEqualTo(expectedRowType);
        assertThat(rowType).isNotEqualTo(Object.class);
        assertThat(rowType).isNotEqualTo(Map.class);
    }

    private static Type responsePayloadType(Class<?> owner, String methodName, Class<?>... parameterTypes) {
        try {
            Method method = owner.getMethod(methodName, parameterTypes);
            Type returnType = method.getGenericReturnType();
            assertThat(returnType)
                    .as("%s.%s return type should be parameterized", owner.getSimpleName(), methodName)
                    .isInstanceOf(ParameterizedType.class);
            ParameterizedType parameterizedType = (ParameterizedType) returnType;
            assertThat(parameterizedType.getRawType()).isEqualTo(CommissionApiResponse.class);
            return parameterizedType.getActualTypeArguments()[0];
        } catch (NoSuchMethodException e) {
            throw new AssertionError("Missing method " + owner.getSimpleName() + "." + methodName, e);
        }
    }
}
