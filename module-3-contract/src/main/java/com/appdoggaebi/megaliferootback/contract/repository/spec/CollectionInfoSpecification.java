package com.appdoggaebi.megaliferootback.contract.repository.spec;

import com.appdoggaebi.megaliferootback.contract.domain.entity.CollectionInfo;
import org.springframework.data.jpa.domain.Specification;
import org.springframework.util.StringUtils;

import java.util.Set;

public class CollectionInfoSpecification {

    private CollectionInfoSpecification() {
    }

    public static Specification<CollectionInfo> insuranceCompanyEquals(String insuranceCompany) {
        return (root, query, cb) ->
                StringUtils.hasText(insuranceCompany)
                        ? cb.equal(root.get("insuranceCompany"), insuranceCompany)
                        : null;
    }

    public static Specification<CollectionInfo> policyNumberEquals(String policyNumber) {
        return (root, query, cb) ->
                StringUtils.hasText(policyNumber)
                        ? cb.equal(root.get("policyNumber"), policyNumber)
                        : null;
    }

    public static Specification<CollectionInfo> employeeCodeEquals(String employeeCode) {
        return (root, query, cb) ->
                StringUtils.hasText(employeeCode)
                        ? cb.equal(root.get("employeeCode"), employeeCode)
                        : null;
    }

    public static Specification<CollectionInfo> collectionDateBetween(String collectionDateFrom, String collectionDateTo) {
        return (root, query, cb) -> {
            String normFrom = collectionDateFrom != null ? collectionDateFrom.replace("-", "") : null;
            String normTo = collectionDateTo != null ? collectionDateTo.replace("-", "") : null;

            if (StringUtils.hasText(normFrom) && StringUtils.hasText(normTo)) {
                return cb.between(root.get("collectionDate"), normFrom, normTo);
            } else if (StringUtils.hasText(normFrom)) {
                return cb.greaterThanOrEqualTo(root.get("collectionDate"), normFrom);
            } else if (StringUtils.hasText(normTo)) {
                return cb.lessThanOrEqualTo(root.get("collectionDate"), normTo);
            }
            return null;
        };
    }

    public static Specification<CollectionInfo> recruitEmployeeCodeEquals(String recruitEmployeeCode) {
        return (root, query, cb) ->
                StringUtils.hasText(recruitEmployeeCode)
                        ? cb.equal(root.get("recruitEmployeeCode"), recruitEmployeeCode)
                        : null;
    }

    public static Specification<CollectionInfo> collectionEmployeeCodeEquals(String collectionEmployeeCode) {
        return (root, query, cb) ->
                StringUtils.hasText(collectionEmployeeCode)
                        ? cb.equal(root.get("collectionEmployeeCode"), collectionEmployeeCode)
                        : null;
    }

    public static Specification<CollectionInfo> collectionStatusEquals(String collectionStatus) {
        return (root, query, cb) ->
                StringUtils.hasText(collectionStatus)
                        ? cb.equal(root.get("collectionStatus"), collectionStatus)
                        : null;
    }

    public static Specification<CollectionInfo> contractorContains(String contractor) {
        return (root, query, cb) ->
                StringUtils.hasText(contractor)
                        ? cb.like(root.get("contractor"), "%" + contractor + "%")
                        : null;
    }

    public static Specification<CollectionInfo> paymentMonthEquals(String paymentMonth) {
        return (root, query, cb) ->
                StringUtils.hasText(paymentMonth)
                        ? cb.equal(root.get("paymentMonth"), paymentMonth.replace("-", ""))
                        : null;
    }

    public static Specification<CollectionInfo> insuranceTypeCodeLike(String insuranceTypeCode) {
        return (root, query, cb) -> {
            if (!StringUtils.hasText(insuranceTypeCode)) return null;
            // S=생보(ISR1xx), L=손보(ISR2xx)
            if ("S".equals(insuranceTypeCode)) {
                return cb.like(root.get("insuranceCompany"), "ISR1%");
            } else if ("L".equals(insuranceTypeCode)) {
                return cb.like(root.get("insuranceCompany"), "ISR2%");
            }
            return null;
        };
    }

    public static Specification<CollectionInfo> employeeCodeIn(Set<String> employeeCodes) {
        return (root, query, cb) ->
                (employeeCodes != null && !employeeCodes.isEmpty())
                        ? root.get("employeeCode").in(employeeCodes)
                        : null;
    }
}
