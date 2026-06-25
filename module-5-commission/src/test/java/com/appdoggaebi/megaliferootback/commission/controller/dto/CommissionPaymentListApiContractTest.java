package com.appdoggaebi.megaliferootback.commission.controller.dto;

import com.appdoggaebi.megaliferootback.commission.controller.CommissionController;
import com.appdoggaebi.megaliferootback.commission.controller.docs.CommissionApi;
import com.appdoggaebi.megaliferootback.commission.service.CommissionPaymentService;
import org.junit.jupiter.api.Test;

import java.lang.reflect.Method;
import java.lang.reflect.ParameterizedType;
import java.lang.reflect.Type;
import java.util.Map;

import static org.assertj.core.api.Assertions.assertThat;

class CommissionPaymentListApiContractTest {

    @Test
    void paymentListExposesTypedRowsInsteadOfMap() {
        assertResponseRowType(
                CommissionApi.class,
                "getCommissionList",
                String.class, String.class, String.class, String.class, String.class,
                String.class, String.class, String.class, String.class
        );
        assertResponseRowType(
                CommissionController.class,
                "getCommissionList",
                String.class, String.class, String.class, String.class, String.class,
                String.class, String.class, String.class, String.class
        );
        assertResponseRowType(
                CommissionPaymentService.class,
                "searchCommissionList",
                String.class, String.class, String.class, String.class,
                String.class, String.class, String.class, String.class
        );
    }

    private static void assertResponseRowType(
            Class<?> owner,
            String methodName,
            Class<?>... parameterTypes
    ) {
        Type rowType = responseRowType(owner, methodName, parameterTypes);

        assertThat(rowType)
                .as("%s.%s response row type", owner.getSimpleName(), methodName)
                .isEqualTo(CommissionPaymentListRowResponse.class);
        assertThat(rowType).isNotEqualTo(Map.class);
        assertThat(rowType).isNotEqualTo(Object.class);
    }

    private static Type responseRowType(Class<?> owner, String methodName, Class<?>... parameterTypes) {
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
