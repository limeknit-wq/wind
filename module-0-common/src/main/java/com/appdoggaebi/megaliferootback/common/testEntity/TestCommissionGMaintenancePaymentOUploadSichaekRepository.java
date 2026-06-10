package com.appdoggaebi.megaliferootback.common.testEntity;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Repository
public interface TestCommissionGMaintenancePaymentOUploadSichaekRepository
        extends JpaRepository<TestCommissionGMaintenancePaymentOUploadSichaek, TestCommissionGMaintenancePaymentOUploadSichaek.Id> {

    List<TestCommissionGMaintenancePaymentOUploadSichaek> findByClosing(String closing);

    List<TestCommissionGMaintenancePaymentOUploadSichaek> findByClosingAndCollectionEmployeeCode(String closing, String collectionEmployeeCode);

    List<TestCommissionGMaintenancePaymentOUploadSichaek> findByClosingAndInsuranceCompanyCode(String closing, String insuranceCompanyCode);

    List<TestCommissionGMaintenancePaymentOUploadSichaek> findByClosingAndCollectionEmployeeCodeAndInsuranceCompanyCode(
            String closing, String collectionEmployeeCode, String insuranceCompanyCode);

    @Transactional
    void deleteByClosing(String closing);
}
