package com.appdoggaebi.megaliferootback.contract.repository.spec;

import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractMaster;
import org.springframework.data.jpa.domain.Specification;
import org.springframework.util.StringUtils;

import java.util.Collection;

public class ContractMasterSpecification {

    private ContractMasterSpecification() {
    }

    /**
     * 조직 필터: 모집사원코드가 주어진 사원코드 목록에 포함되는 계약 조회
     */
    public static Specification<ContractMaster> recruitEmployeeCodeIn(Collection<String> employeeCodes) {
        return (root, query, cb) ->
                employeeCodes != null && !employeeCodes.isEmpty()
                        ? root.get("recruitEmployeeCode").in(employeeCodes)
                        : null;
    }

    /**
     * 조직 필터: 수금사원코드가 주어진 사원코드 목록에 포함되는 계약 조회
     */
    public static Specification<ContractMaster> collectionEmployeeCodeIn(Collection<String> employeeCodes) {
        return (root, query, cb) ->
                employeeCodes != null && !employeeCodes.isEmpty()
                        ? root.get("collectionEmployeeCode").in(employeeCodes)
                        : null;
    }

    public static Specification<ContractMaster> insuranceCompanyCodeEquals(String insuranceCompanyCode) {
        return (root, query, cb) ->
                StringUtils.hasText(insuranceCompanyCode)
                        ? cb.equal(root.get("insuranceCompanyCode"), insuranceCompanyCode)
                        : null;
    }

    public static Specification<ContractMaster> policyNumberEquals(String policyNumber) {
        return (root, query, cb) ->
                StringUtils.hasText(policyNumber)
                        ? cb.equal(root.get("policyNumber"), policyNumber)
                        : null;
    }

    public static Specification<ContractMaster> contractDateBetween(String contractDateFrom, String contractDateTo) {
        return (root, query, cb) -> {
            if (StringUtils.hasText(contractDateFrom) && StringUtils.hasText(contractDateTo)) {
                return cb.between(root.get("contractDate"), contractDateFrom, contractDateTo);
            } else if (StringUtils.hasText(contractDateFrom)) {
                return cb.greaterThanOrEqualTo(root.get("contractDate"), contractDateFrom);
            } else if (StringUtils.hasText(contractDateTo)) {
                return cb.lessThanOrEqualTo(root.get("contractDate"), contractDateTo);
            }
            return null;
        };
    }

    public static Specification<ContractMaster> contractStatusEquals(String contractStatus) {
        return (root, query, cb) ->
                StringUtils.hasText(contractStatus)
                        ? cb.equal(root.get("contractStatus"), contractStatus)
                        : null;
    }

    public static Specification<ContractMaster> contractorNameContains(String contractorName) {
        return (root, query, cb) ->
                StringUtils.hasText(contractorName)
                        ? cb.like(root.get("contractorName"), "%" + contractorName + "%")
                        : null;
    }

    public static Specification<ContractMaster> insuredNameContains(String insuredName) {
        return (root, query, cb) ->
                StringUtils.hasText(insuredName)
                        ? cb.like(root.get("insuredName"), "%" + insuredName + "%")
                        : null;
    }

    public static Specification<ContractMaster> recruitEmployeeCodeEquals(String recruitEmployeeCode) {
        return (root, query, cb) ->
                StringUtils.hasText(recruitEmployeeCode)
                        ? cb.equal(root.get("recruitEmployeeCode"), recruitEmployeeCode)
                        : null;
    }

    public static Specification<ContractMaster> collectionEmployeeCodeEquals(String collectionEmployeeCode) {
        return (root, query, cb) ->
                StringUtils.hasText(collectionEmployeeCode)
                        ? cb.equal(root.get("collectionEmployeeCode"), collectionEmployeeCode)
                        : null;
    }

    public static Specification<ContractMaster> contractTypeEquals(String contractType) {
        return (root, query, cb) ->
                StringUtils.hasText(contractType)
                        ? cb.equal(root.get("contractType"), contractType)
                        : null;
    }

    public static Specification<ContractMaster> insuranceTypeCodeEquals(String insuranceTypeCode) {
        return (root, query, cb) ->
                StringUtils.hasText(insuranceTypeCode)
                        ? cb.equal(root.get("insuranceTypeCode"), insuranceTypeCode)
                        : null;
    }

    public static Specification<ContractMaster> productGroupEquals(String productGroup) {
        return (root, query, cb) ->
                StringUtils.hasText(productGroup)
                        ? cb.equal(root.get("productGroup"), productGroup)
                        : null;
    }
}
