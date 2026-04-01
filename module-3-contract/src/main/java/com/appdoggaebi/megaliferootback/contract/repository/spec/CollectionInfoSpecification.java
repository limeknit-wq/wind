package com.appdoggaebi.megaliferootback.contract.repository.spec;

import com.appdoggaebi.megaliferootback.contract.domain.entity.CollectionInfo;
import org.springframework.data.jpa.domain.Specification;
import org.springframework.util.StringUtils;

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
            if (StringUtils.hasText(collectionDateFrom) && StringUtils.hasText(collectionDateTo)) {
                return cb.between(root.get("collectionDate"), collectionDateFrom, collectionDateTo);
            } else if (StringUtils.hasText(collectionDateFrom)) {
                return cb.greaterThanOrEqualTo(root.get("collectionDate"), collectionDateFrom);
            } else if (StringUtils.hasText(collectionDateTo)) {
                return cb.lessThanOrEqualTo(root.get("collectionDate"), collectionDateTo);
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
}
