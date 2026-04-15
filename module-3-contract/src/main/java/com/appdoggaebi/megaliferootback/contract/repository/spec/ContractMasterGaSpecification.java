package com.appdoggaebi.megaliferootback.contract.repository.spec;

import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractMasterGa;
import org.springframework.data.jpa.domain.Specification;
import org.springframework.util.StringUtils;

import java.util.Collection;

public class ContractMasterGaSpecification {

    private ContractMasterGaSpecification() {
    }

    /**
     * 조직 필터: 모집사원코드가 주어진 사원코드 목록에 포함되는 계약 조회
     */
    public static Specification<ContractMasterGa> recruitEmployeeCodeIn(Collection<String> employeeCodes) {
        return (root, query, cb) ->
                employeeCodes != null && !employeeCodes.isEmpty()
                        ? root.get("recruitEmployeeCode").in(employeeCodes)
                        : null;
    }

    /**
     * 조직 필터: 수금사원코드가 주어진 사원코드 목록에 포함되는 계약 조회
     */
    public static Specification<ContractMasterGa> collectionEmployeeCodeIn(Collection<String> employeeCodes) {
        return (root, query, cb) ->
                employeeCodes != null && !employeeCodes.isEmpty()
                        ? root.get("collectionEmployeeCode").in(employeeCodes)
                        : null;
    }

    public static Specification<ContractMasterGa> policyNumberEquals(String policyNumber) {
        return (root, query, cb) ->
                StringUtils.hasText(policyNumber)
                        ? cb.equal(root.get("policyNumber"), policyNumber)
                        : null;
    }

    public static Specification<ContractMasterGa> contractDateBetween(String contractDateFrom, String contractDateTo) {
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

    public static Specification<ContractMasterGa> contractStatusEquals(String contractStatus) {
        return (root, query, cb) ->
                StringUtils.hasText(contractStatus)
                        ? cb.equal(root.get("contractStatus"), contractStatus)
                        : null;
    }

    public static Specification<ContractMasterGa> contractorContains(String contractor) {
        return (root, query, cb) ->
                StringUtils.hasText(contractor)
                        ? cb.like(root.get("contractor"), "%" + contractor + "%")
                        : null;
    }

    public static Specification<ContractMasterGa> insuredContains(String insured) {
        return (root, query, cb) ->
                StringUtils.hasText(insured)
                        ? cb.like(root.get("insured"), "%" + insured + "%")
                        : null;
    }

    public static Specification<ContractMasterGa> recruitEmployeeCodeEquals(String recruitEmployeeCode) {
        return (root, query, cb) ->
                StringUtils.hasText(recruitEmployeeCode)
                        ? cb.equal(root.get("recruitEmployeeCode"), recruitEmployeeCode)
                        : null;
    }

    public static Specification<ContractMasterGa> collectionEmployeeCodeEquals(String collectionEmployeeCode) {
        return (root, query, cb) ->
                StringUtils.hasText(collectionEmployeeCode)
                        ? cb.equal(root.get("collectionEmployeeCode"), collectionEmployeeCode)
                        : null;
    }

    public static Specification<ContractMasterGa> contractTypeEquals(String contractType) {
        return (root, query, cb) ->
                StringUtils.hasText(contractType)
                        ? cb.equal(root.get("contractType"), contractType)
                        : null;
    }

    public static Specification<ContractMasterGa> partnerCompanyEquals(String partnerCompany) {
        return (root, query, cb) ->
                StringUtils.hasText(partnerCompany)
                        ? cb.equal(root.get("partnerCompany"), partnerCompany)
                        : null;
    }

    public static Specification<ContractMasterGa> insuranceTypeCodeEquals(String insuranceTypeCode) {
        return (root, query, cb) ->
                StringUtils.hasText(insuranceTypeCode)
                        ? cb.equal(root.get("insuranceTypeCode"), insuranceTypeCode)
                        : null;
    }

    public static Specification<ContractMasterGa> productCategoryEquals(String productCategory) {
        return (root, query, cb) ->
                StringUtils.hasText(productCategory)
                        ? cb.equal(root.get("productCategory"), productCategory)
                        : null;
    }
}
