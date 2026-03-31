package com.appdoggaebi.megaliferootback.domain.entity;

import static com.querydsl.core.types.PathMetadataFactory.*;

import com.querydsl.core.types.dsl.*;

import com.querydsl.core.types.PathMetadata;
import javax.annotation.processing.Generated;
import com.querydsl.core.types.Path;
import com.querydsl.core.types.dsl.PathInits;


/**
 * QProfitLossAnalysisPaidCommissionOv is a Querydsl query type for ProfitLossAnalysisPaidCommissionOv
 */
@Generated("com.querydsl.codegen.DefaultEntitySerializer")
public class QProfitLossAnalysisPaidCommissionOv extends EntityPathBase<ProfitLossAnalysisPaidCommissionOv> {

    private static final long serialVersionUID = 72715221L;

    private static final PathInits INITS = PathInits.DIRECT2;

    public static final QProfitLossAnalysisPaidCommissionOv profitLossAnalysisPaidCommissionOv = new QProfitLossAnalysisPaidCommissionOv("profitLossAnalysisPaidCommissionOv");

    public final NumberPath<Long> actualIncomeCommissionAmount = createNumber("actualIncomeCommissionAmount", Long.class);

    public final NumberPath<java.math.BigDecimal> bcPaymentRate = createNumber("bcPaymentRate", java.math.BigDecimal.class);

    public final StringPath branchCode = createString("branchCode");

    public final StringPath collectionEmployeeCode = createString("collectionEmployeeCode");

    public final StringPath commissionType = createString("commissionType");

    public final NumberPath<Integer> contractCode = createNumber("contractCode", Integer.class);

    public final QContractMaster contractMaster;

    public final StringPath creationDate = createString("creationDate");

    public final NumberPath<Long> divisionManagerOv = createNumber("divisionManagerOv", Long.class);

    public final QEmployee employee;

    public final StringPath employeeCode = createString("employeeCode");

    public final NumberPath<Long> expectedPayment = createNumber("expectedPayment", Long.class);

    public final NumberPath<Long> gaAdjustedPerformance = createNumber("gaAdjustedPerformance", Long.class);

    public final StringPath headquartersCode = createString("headquartersCode");

    public final NumberPath<Long> initialExpectedPayment = createNumber("initialExpectedPayment", Long.class);

    public final NumberPath<Long> initialIncomeCommissionAmount = createNumber("initialIncomeCommissionAmount", Long.class);

    public final NumberPath<Integer> installment = createNumber("installment", Integer.class);

    public final StringPath partnerCompany = createString("partnerCompany");

    public final StringPath paymentDate = createString("paymentDate");

    public final NumberPath<java.math.BigDecimal> paymentRate = createNumber("paymentRate", java.math.BigDecimal.class);

    public final StringPath policyNumber = createString("policyNumber");

    public final StringPath registrar = createString("registrar");

    public final StringPath subBranchCode = createString("subBranchCode");

    public final NumberPath<Long> subBranchManagerOv = createNumber("subBranchManagerOv", Long.class);

    public final DateTimePath<java.time.LocalDateTime> systemDate = createDateTime("systemDate", java.time.LocalDateTime.class);

    public final StringPath teamCode = createString("teamCode");

    public final NumberPath<Long> teamLeaderOv = createNumber("teamLeaderOv", Long.class);

    public final NumberPath<Long> unpaidAmount = createNumber("unpaidAmount", Long.class);

    public final NumberPath<Integer> unpaidInstallment = createNumber("unpaidInstallment", Integer.class);

    public QProfitLossAnalysisPaidCommissionOv(String variable) {
        this(ProfitLossAnalysisPaidCommissionOv.class, forVariable(variable), INITS);
    }

    public QProfitLossAnalysisPaidCommissionOv(Path<? extends ProfitLossAnalysisPaidCommissionOv> path) {
        this(path.getType(), path.getMetadata(), PathInits.getFor(path.getMetadata(), INITS));
    }

    public QProfitLossAnalysisPaidCommissionOv(PathMetadata metadata) {
        this(metadata, PathInits.getFor(metadata, INITS));
    }

    public QProfitLossAnalysisPaidCommissionOv(PathMetadata metadata, PathInits inits) {
        this(ProfitLossAnalysisPaidCommissionOv.class, metadata, inits);
    }

    public QProfitLossAnalysisPaidCommissionOv(Class<? extends ProfitLossAnalysisPaidCommissionOv> type, PathMetadata metadata, PathInits inits) {
        super(type, metadata, inits);
        this.contractMaster = inits.isInitialized("contractMaster") ? new QContractMaster(forProperty("contractMaster"), inits.get("contractMaster")) : null;
        this.employee = inits.isInitialized("employee") ? new QEmployee(forProperty("employee"), inits.get("employee")) : null;
    }

}

