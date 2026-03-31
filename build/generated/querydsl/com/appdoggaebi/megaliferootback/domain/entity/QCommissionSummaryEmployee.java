package com.appdoggaebi.megaliferootback.domain.entity;

import static com.querydsl.core.types.PathMetadataFactory.*;

import com.querydsl.core.types.dsl.*;

import com.querydsl.core.types.PathMetadata;
import javax.annotation.processing.Generated;
import com.querydsl.core.types.Path;
import com.querydsl.core.types.dsl.PathInits;


/**
 * QCommissionSummaryEmployee is a Querydsl query type for CommissionSummaryEmployee
 */
@Generated("com.querydsl.codegen.DefaultEntitySerializer")
public class QCommissionSummaryEmployee extends EntityPathBase<CommissionSummaryEmployee> {

    private static final long serialVersionUID = 1581323381L;

    private static final PathInits INITS = PathInits.DIRECT2;

    public static final QCommissionSummaryEmployee commissionSummaryEmployee = new QCommissionSummaryEmployee("commissionSummaryEmployee");

    public final NumberPath<Long> actualPayment = createNumber("actualPayment", Long.class);

    public final QBranch branch;

    public final StringPath branchCode = createString("branchCode");

    public final NumberPath<Integer> cancellationCount = createNumber("cancellationCount", Integer.class);

    public final NumberPath<Long> currentMonthRecoveryAmount = createNumber("currentMonthRecoveryAmount", Long.class);

    public final NumberPath<Long> currentMonthUnrecoveredBalance = createNumber("currentMonthUnrecoveredBalance", Long.class);

    public final QEmployee employee;

    public final StringPath employeeCode = createString("employeeCode");

    public final QHeadquarters headquarters;

    public final StringPath headquartersCode = createString("headquartersCode");

    public final NumberPath<Long> holdPayment = createNumber("holdPayment", Long.class);

    public final NumberPath<Long> holdReleasedPayment = createNumber("holdReleasedPayment", Long.class);

    public final NumberPath<Long> incomeTax = createNumber("incomeTax", Long.class);

    public final NumberPath<Integer> maintenanceContractCount = createNumber("maintenanceContractCount", Integer.class);

    public final NumberPath<Long> maintenanceContractPremium = createNumber("maintenanceContractPremium", Long.class);

    public final NumberPath<Integer> newContractCount = createNumber("newContractCount", Integer.class);

    public final NumberPath<Long> newContractPremium = createNumber("newContractPremium", Long.class);

    public final NumberPath<Long> otherDeductionPostTax = createNumber("otherDeductionPostTax", Long.class);

    public final NumberPath<Long> otherDeductionPreTax = createNumber("otherDeductionPreTax", Long.class);

    public final NumberPath<Long> otherPaymentDeductionPostTaxCount = createNumber("otherPaymentDeductionPostTaxCount", Long.class);

    public final NumberPath<Long> otherPaymentDeductionPreTaxCount = createNumber("otherPaymentDeductionPreTaxCount", Long.class);

    public final NumberPath<Long> otherPaymentPostTax = createNumber("otherPaymentPostTax", Long.class);

    public final NumberPath<Long> otherPaymentPreTax = createNumber("otherPaymentPreTax", Long.class);

    public final NumberPath<Long> otherPaymentPreTaxGoods = createNumber("otherPaymentPreTaxGoods", Long.class);

    public final NumberPath<Long> paidCommission = createNumber("paidCommission", Long.class);

    public final StringPath paymentDate = createString("paymentDate");

    public final StringPath paymentType = createString("paymentType");

    public final NumberPath<Long> postTaxPayment = createNumber("postTaxPayment", Long.class);

    public final NumberPath<Long> preTaxPayment = createNumber("preTaxPayment", Long.class);

    public final NumberPath<Long> previousMonthUnrecoveredBalance = createNumber("previousMonthUnrecoveredBalance", Long.class);

    public final NumberPath<Long> refundCommission = createNumber("refundCommission", Long.class);

    public final StringPath registrar = createString("registrar");

    public final StringPath remarks = createString("remarks");

    public final NumberPath<Long> residentTax = createNumber("residentTax", Long.class);

    public final QSubBranch subBranch;

    public final StringPath subBranchCode = createString("subBranchCode");

    public final DateTimePath<java.time.LocalDateTime> systemDate = createDateTime("systemDate", java.time.LocalDateTime.class);

    public final StringPath teamCode = createString("teamCode");

    public final NumberPath<Long> vat = createNumber("vat", Long.class);

    public QCommissionSummaryEmployee(String variable) {
        this(CommissionSummaryEmployee.class, forVariable(variable), INITS);
    }

    public QCommissionSummaryEmployee(Path<? extends CommissionSummaryEmployee> path) {
        this(path.getType(), path.getMetadata(), PathInits.getFor(path.getMetadata(), INITS));
    }

    public QCommissionSummaryEmployee(PathMetadata metadata) {
        this(metadata, PathInits.getFor(metadata, INITS));
    }

    public QCommissionSummaryEmployee(PathMetadata metadata, PathInits inits) {
        this(CommissionSummaryEmployee.class, metadata, inits);
    }

    public QCommissionSummaryEmployee(Class<? extends CommissionSummaryEmployee> type, PathMetadata metadata, PathInits inits) {
        super(type, metadata, inits);
        this.branch = inits.isInitialized("branch") ? new QBranch(forProperty("branch")) : null;
        this.employee = inits.isInitialized("employee") ? new QEmployee(forProperty("employee"), inits.get("employee")) : null;
        this.headquarters = inits.isInitialized("headquarters") ? new QHeadquarters(forProperty("headquarters")) : null;
        this.subBranch = inits.isInitialized("subBranch") ? new QSubBranch(forProperty("subBranch")) : null;
    }

}

