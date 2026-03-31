package com.appdoggaebi.megaliferootback.domain.entity;

import static com.querydsl.core.types.PathMetadataFactory.*;

import com.querydsl.core.types.dsl.*;

import com.querydsl.core.types.PathMetadata;
import javax.annotation.processing.Generated;
import com.querydsl.core.types.Path;
import com.querydsl.core.types.dsl.PathInits;


/**
 * QCommissionDetailEmployee is a Querydsl query type for CommissionDetailEmployee
 */
@Generated("com.querydsl.codegen.DefaultEntitySerializer")
public class QCommissionDetailEmployee extends EntityPathBase<CommissionDetailEmployee> {

    private static final long serialVersionUID = 1494013438L;

    private static final PathInits INITS = PathInits.DIRECT2;

    public static final QCommissionDetailEmployee commissionDetailEmployee = new QCommissionDetailEmployee("commissionDetailEmployee");

    public final QBranch branch;

    public final StringPath branchCode = createString("branchCode");

    public final StringPath closingType = createString("closingType");

    public final StringPath collectionEmployeeCode = createString("collectionEmployeeCode");

    public final StringPath commissionAggregationType = createString("commissionAggregationType");

    public final StringPath commissionName = createString("commissionName");

    public final StringPath commissionType = createString("commissionType");

    public final StringPath commissionTypeName = createString("commissionTypeName");

    public final NumberPath<Long> convertedInsurancePremium = createNumber("convertedInsurancePremium", Long.class);

    public final QEmployee employee;

    public final StringPath employeeCode = createString("employeeCode");

    public final QHeadquarters headquarters;

    public final StringPath headquartersCode = createString("headquartersCode");

    public final NumberPath<Integer> installment = createNumber("installment", Integer.class);

    public final NumberPath<Long> paidInsurancePremium = createNumber("paidInsurancePremium", Long.class);

    public final StringPath partnerCompany = createString("partnerCompany");

    public final NumberPath<Long> paymentAmount = createNumber("paymentAmount", Long.class);

    public final StringPath paymentDate = createString("paymentDate");

    public final NumberPath<java.math.BigDecimal> paymentRate = createNumber("paymentRate", java.math.BigDecimal.class);

    public final StringPath paymentType = createString("paymentType");

    public final StringPath policyNumber = createString("policyNumber");

    public final StringPath previousPaymentDate = createString("previousPaymentDate");

    public final StringPath productName = createString("productName");

    public final StringPath registrar = createString("registrar");

    public final StringPath remarks = createString("remarks");

    public final QSubBranch subBranch;

    public final StringPath subBranchCode = createString("subBranchCode");

    public final DateTimePath<java.time.LocalDateTime> systemDate = createDateTime("systemDate", java.time.LocalDateTime.class);

    public final QTeam team;

    public final StringPath teamCode = createString("teamCode");

    public QCommissionDetailEmployee(String variable) {
        this(CommissionDetailEmployee.class, forVariable(variable), INITS);
    }

    public QCommissionDetailEmployee(Path<? extends CommissionDetailEmployee> path) {
        this(path.getType(), path.getMetadata(), PathInits.getFor(path.getMetadata(), INITS));
    }

    public QCommissionDetailEmployee(PathMetadata metadata) {
        this(metadata, PathInits.getFor(metadata, INITS));
    }

    public QCommissionDetailEmployee(PathMetadata metadata, PathInits inits) {
        this(CommissionDetailEmployee.class, metadata, inits);
    }

    public QCommissionDetailEmployee(Class<? extends CommissionDetailEmployee> type, PathMetadata metadata, PathInits inits) {
        super(type, metadata, inits);
        this.branch = inits.isInitialized("branch") ? new QBranch(forProperty("branch")) : null;
        this.employee = inits.isInitialized("employee") ? new QEmployee(forProperty("employee"), inits.get("employee")) : null;
        this.headquarters = inits.isInitialized("headquarters") ? new QHeadquarters(forProperty("headquarters")) : null;
        this.subBranch = inits.isInitialized("subBranch") ? new QSubBranch(forProperty("subBranch")) : null;
        this.team = inits.isInitialized("team") ? new QTeam(forProperty("team")) : null;
    }

}

