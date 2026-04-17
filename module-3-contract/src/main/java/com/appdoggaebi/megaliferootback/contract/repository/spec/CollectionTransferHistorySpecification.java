package com.appdoggaebi.megaliferootback.contract.repository.spec;

import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractMasterCollectionTransferHistory;
import org.springframework.data.jpa.domain.Specification;
import org.springframework.util.StringUtils;

import java.util.Collection;

public class CollectionTransferHistorySpecification {

    private CollectionTransferHistorySpecification() {
    }

    public static Specification<ContractMasterCollectionTransferHistory> transferDateBetween(String from, String to) {
        return (root, query, cb) -> {
            String normFrom = from != null ? from.replace("-", "") : null;
            String normTo = to != null ? to.replace("-", "") : null;
            if (StringUtils.hasText(normFrom) && StringUtils.hasText(normTo)) {
                return cb.between(root.get("DateValue"), normFrom, normTo);
            } else if (StringUtils.hasText(normFrom)) {
                return cb.greaterThanOrEqualTo(root.get("DateValue"), normFrom);
            } else if (StringUtils.hasText(normTo)) {
                return cb.lessThanOrEqualTo(root.get("DateValue"), normTo);
            }
            return null;
        };
    }

    public static Specification<ContractMasterCollectionTransferHistory> categoryEquals(String transferType) {
        return (root, query, cb) ->
                StringUtils.hasText(transferType) ? cb.equal(root.get("Category"), transferType) : null;
    }

    public static Specification<ContractMasterCollectionTransferHistory> reasonContains(String reason) {
        return (root, query, cb) ->
                StringUtils.hasText(reason) ? cb.like(root.get("colUnnamed"), "%" + reason + "%") : null;
    }

    public static Specification<ContractMasterCollectionTransferHistory> previousCollectionEmployeeCodeEquals(String code) {
        return (root, query, cb) ->
                StringUtils.hasText(code) ? cb.equal(root.get("CollectionEmployeeCode"), code) : null;
    }

    public static Specification<ContractMasterCollectionTransferHistory> currentCollectionEmployeeCodeEquals(String code) {
        return (root, query, cb) ->
                StringUtils.hasText(code) ? cb.equal(root.get("CollectionEmployeeCode2"), code) : null;
    }

    public static Specification<ContractMasterCollectionTransferHistory> previousCollectionEmployeeCodeIn(Collection<String> codes) {
        return (root, query, cb) ->
                codes != null && !codes.isEmpty() ? root.get("CollectionEmployeeCode").in(codes) : null;
    }

    public static Specification<ContractMasterCollectionTransferHistory> currentCollectionEmployeeCodeIn(Collection<String> codes) {
        return (root, query, cb) ->
                codes != null && !codes.isEmpty() ? root.get("CollectionEmployeeCode2").in(codes) : null;
    }
}
