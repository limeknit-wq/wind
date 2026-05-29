package com.appdoggaebi.megaliferootback.common.testEntity;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Repository
public interface TestCommissionGMaintenancePaymentOUploadRepository
        extends JpaRepository<TestCommissionGMaintenancePaymentOUpload, TestCommissionGMaintenancePaymentOUpload.Id> {

    List<TestCommissionGMaintenancePaymentOUpload> findByClosing(String closing);

    List<TestCommissionGMaintenancePaymentOUpload> findByClosingAndCollectionEmployeeCode(String closing, String collectionEmployeeCode);

    List<TestCommissionGMaintenancePaymentOUpload> findByClosingAndInsuranceCompanyCode(String closing, String insuranceCompanyCode);

    List<TestCommissionGMaintenancePaymentOUpload> findByClosingAndCollectionEmployeeCodeAndInsuranceCompanyCode(
            String closing, String collectionEmployeeCode, String insuranceCompanyCode);

    @Transactional
    void deleteByClosing(String closing);
}
