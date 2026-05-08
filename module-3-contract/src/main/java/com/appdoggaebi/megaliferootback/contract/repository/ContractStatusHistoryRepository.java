package com.appdoggaebi.megaliferootback.contract.repository;

import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractStatusHistory;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.List;

public interface ContractStatusHistoryRepository
        extends JpaRepository<ContractStatusHistory, ContractStatusHistory.Id> {

    List<ContractStatusHistory> findByInsuranceCompanyCodeAndPolicyNumber(
            String insuranceCompanyCode, String policyNumber);

    List<ContractStatusHistory> findByInsuranceCompanyCodeAndPolicyNumberOrderBySerialNumberDesc(
            String insuranceCompanyCode, String policyNumber);

    List<ContractStatusHistory> findByContractStatus(String contractStatus);

    /**
     * 보험사코드+증권번호 목록에 해당하는 이력 중 convertedP1stYear > 0인 것만 조회
     * (최초 정상 이력에서 환산P 복원용)
     */
    @Query("SELECT h FROM ContractStatusHistory h " +
           "WHERE CONCAT(h.insuranceCompanyCode, '|', h.policyNumber) IN :keys " +
           "AND h.convertedP1stYear > 0 " +
           "ORDER BY h.serialNumber ASC")
    List<ContractStatusHistory> findByKeysWithConvertedPremium(@Param("keys") List<String> keys);
}
