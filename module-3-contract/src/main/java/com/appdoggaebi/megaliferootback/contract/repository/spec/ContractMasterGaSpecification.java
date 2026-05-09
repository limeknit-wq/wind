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

    /**
     * 조직 필터: 모집사원코드 OR 수금사원코드가 주어진 사원코드 목록에 포함
     */
    public static Specification<ContractMasterGa> orgEmployeeCodeIn(Collection<String> employeeCodes) {
        return (root, query, cb) -> {
            if (employeeCodes == null || employeeCodes.isEmpty()) return null;
            return cb.or(
                    root.get("recruitEmployeeCode").in(employeeCodes),
                    root.get("collectionEmployeeCode").in(employeeCodes)
            );
        };
    }

    public static Specification<ContractMasterGa> policyNumberEquals(String policyNumber) {
        return (root, query, cb) ->
                StringUtils.hasText(policyNumber)
                        ? cb.equal(root.get("policyNumber"), policyNumber)
                        : null;
    }

    public static Specification<ContractMasterGa> contractDateBetween(String contractDateFrom, String contractDateTo) {
        return (root, query, cb) -> {
            String normFrom = contractDateFrom != null ? contractDateFrom.replace("-", "") : null;
            String normTo = contractDateTo != null ? contractDateTo.replace("-", "") : null;

            if (StringUtils.hasText(normFrom) && StringUtils.hasText(normTo)) {
                return cb.between(root.get("contractDate"), normFrom, normTo);
            } else if (StringUtils.hasText(normFrom)) {
                return cb.greaterThanOrEqualTo(root.get("contractDate"), normFrom);
            } else if (StringUtils.hasText(normTo)) {
                return cb.lessThanOrEqualTo(root.get("contractDate"), normTo);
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
                        ? cb.or(cb.equal(root.get("contractType"), contractType),
                                cb.isNull(root.get("contractType")))
                        : null;
    }

    public static Specification<ContractMasterGa> partnerCompanyEquals(String partnerCompany) {
        return (root, query, cb) ->
                StringUtils.hasText(partnerCompany)
                        ? cb.equal(root.get("partnerCompany"), partnerCompany)
                        : null;
    }

    /**
     * 생손보구분 필터: 프론트에서 'life'/'nonlife' 전달 시 DB의 '생%'/'손%' LIKE 매칭
     */
    public static Specification<ContractMasterGa> insuranceTypeCodeEquals(String insuranceTypeCode) {
        return (root, query, cb) -> {
            if (!StringUtils.hasText(insuranceTypeCode)) return null;
            if ("life".equals(insuranceTypeCode)) {
                return cb.like(root.get("insuranceTypeCode"), "생%");
            } else if ("nonlife".equals(insuranceTypeCode)) {
                return cb.like(root.get("insuranceTypeCode"), "손%");
            }
            return cb.equal(root.get("insuranceTypeCode"), insuranceTypeCode);
        };
    }

    public static Specification<ContractMasterGa> productCategoryEquals(String productCategory) {
        return (root, query, cb) ->
                StringUtils.hasText(productCategory)
                        ? cb.equal(root.get("productCategory"), productCategory)
                        : null;
    }

    public static Specification<ContractMasterGa> paymentMethodEquals(String paymentMethod) {
        return (root, query, cb) ->
                StringUtils.hasText(paymentMethod)
                        ? cb.equal(root.get("paymentMethod"), paymentMethod)
                        : null;
    }

    /**
     * 간편등록 필터: 간편등록일자가 존재하는 건만 조회 (계약간편등록 화면용)
     */
    public static Specification<ContractMasterGa> simpleRegistrationOnly() {
        return (root, query, cb) ->
                cb.and(
                        cb.isNotNull(root.get("RegisterDate")),
                        cb.notEqual(root.get("RegisterDate"), "")
                );
    }
}
