package com.appdoggaebi.megaliferootback.domain.entity;

import static com.querydsl.core.types.PathMetadataFactory.*;

import com.querydsl.core.types.dsl.*;

import com.querydsl.core.types.PathMetadata;
import javax.annotation.processing.Generated;
import com.querydsl.core.types.Path;


/**
 * QProfitLossAnalysis is a Querydsl query type for ProfitLossAnalysis
 */
@Generated("com.querydsl.codegen.DefaultEntitySerializer")
public class QProfitLossAnalysis extends EntityPathBase<ProfitLossAnalysis> {

    private static final long serialVersionUID = 1025734807L;

    public static final QProfitLossAnalysis profitLossAnalysis = new QProfitLossAnalysis("profitLossAnalysis");

    public final NumberPath<java.math.BigDecimal> bcPaymentRate = createNumber("bcPaymentRate", java.math.BigDecimal.class);

    public final StringPath closingDate = createString("closingDate");

    public final NumberPath<Integer> contractCode = createNumber("contractCode", Integer.class);

    public final StringPath contractType = createString("contractType");

    public final NumberPath<Long> convertedInsurancePremium = createNumber("convertedInsurancePremium", Long.class);

    public final NumberPath<Long> convertedInsurancePremium2ndYear = createNumber("convertedInsurancePremium2ndYear", Long.class);

    public final NumberPath<Long> convertedInsurancePremium3rdYear = createNumber("convertedInsurancePremium3rdYear", Long.class);

    public final StringPath creationDate = createString("creationDate");

    public final NumberPath<Long> efficiencyPerformance = createNumber("efficiencyPerformance", Long.class);

    public final StringPath employeeCode = createString("employeeCode");

    public final NumberPath<Long> expectedPayment = createNumber("expectedPayment", Long.class);

    public final NumberPath<Long> initialExpectedPayment = createNumber("initialExpectedPayment", Long.class);

    public final NumberPath<Integer> installment = createNumber("installment", Integer.class);

    public final NumberPath<Long> paidInsurancePremium = createNumber("paidInsurancePremium", Long.class);

    public final StringPath partnerCompany = createString("partnerCompany");

    public final NumberPath<java.math.BigDecimal> paymentRate = createNumber("paymentRate", java.math.BigDecimal.class);

    public final StringPath policyNumber = createString("policyNumber");

    public final StringPath productCategory = createString("productCategory");

    public final StringPath registrar = createString("registrar");

    public final DateTimePath<java.time.LocalDateTime> systemDate = createDateTime("systemDate", java.time.LocalDateTime.class);

    public QProfitLossAnalysis(String variable) {
        super(ProfitLossAnalysis.class, forVariable(variable));
    }

    public QProfitLossAnalysis(Path<? extends ProfitLossAnalysis> path) {
        super(path.getType(), path.getMetadata());
    }

    public QProfitLossAnalysis(PathMetadata metadata) {
        super(ProfitLossAnalysis.class, metadata);
    }

}

