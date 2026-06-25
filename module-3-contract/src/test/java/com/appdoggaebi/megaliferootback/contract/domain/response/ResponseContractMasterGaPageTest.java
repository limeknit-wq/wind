package com.appdoggaebi.megaliferootback.contract.domain.response;

import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractMasterGa;
import org.junit.jupiter.api.Test;

import java.lang.reflect.Field;
import java.lang.reflect.Modifier;
import java.lang.reflect.RecordComponent;
import java.util.Arrays;
import java.util.Map;

import static org.assertj.core.api.Assertions.assertThat;

class ResponseContractMasterGaPageTest {

    @Test
    void responseDoesNotExposeUntypedMapFields() {
        assertThat(Arrays.stream(ResponseContractMasterGaPage.class.getDeclaredFields())
                .filter(field -> !Modifier.isStatic(field.getModifiers()))
                .map(Field::getType)
                .anyMatch(Map.class::isAssignableFrom))
                .isFalse();
    }

    @Test
    void summaryUsesFrontendGaPremiumFieldsBackedByEntity() throws NoSuchFieldException {
        assertThat(ResponseContractMasterGaPage.class.getDeclaredField("summary").getType())
                .isEqualTo(ContractGaSummaryResponse.class);
        assertThat(Arrays.stream(ContractGaSummaryResponse.class.getRecordComponents())
                .map(RecordComponent::getName))
                .containsExactly("paidPremium", "convertedPremium", "convertedPremium2", "convertedPremium3");

        assertThat(ContractMasterGa.class.getDeclaredField("paidPremium").getType()).isEqualTo(Integer.class);
        assertThat(ContractMasterGa.class.getDeclaredField("convertedPremium").getType()).isEqualTo(Integer.class);
        assertThat(ContractMasterGa.class.getDeclaredField("convertedPremium2").getType()).isEqualTo(Integer.class);
        assertThat(ContractMasterGa.class.getDeclaredField("convertedPremium3").getType()).isEqualTo(Integer.class);
    }
}
