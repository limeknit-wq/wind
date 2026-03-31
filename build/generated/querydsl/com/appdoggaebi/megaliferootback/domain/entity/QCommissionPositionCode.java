package com.appdoggaebi.megaliferootback.domain.entity;

import static com.querydsl.core.types.PathMetadataFactory.*;

import com.querydsl.core.types.dsl.*;

import com.querydsl.core.types.PathMetadata;
import javax.annotation.processing.Generated;
import com.querydsl.core.types.Path;


/**
 * QCommissionPositionCode is a Querydsl query type for CommissionPositionCode
 */
@Generated("com.querydsl.codegen.DefaultEntitySerializer")
public class QCommissionPositionCode extends EntityPathBase<CommissionPositionCode> {

    private static final long serialVersionUID = -1735934379L;

    public static final QCommissionPositionCode commissionPositionCode1 = new QCommissionPositionCode("commissionPositionCode1");

    public final NumberPath<Integer> commissionPositionCode = createNumber("commissionPositionCode", Integer.class);

    public final StringPath commissionPositionName = createString("commissionPositionName");

    public final StringPath exceptionType = createString("exceptionType");

    public final NumberPath<java.math.BigDecimal> lifeFirstPayRate = createNumber("lifeFirstPayRate", java.math.BigDecimal.class);

    public final NumberPath<java.math.BigDecimal> lifeFirstYearPayRate = createNumber("lifeFirstYearPayRate", java.math.BigDecimal.class);

    public final NumberPath<java.math.BigDecimal> lifeOvPayRate = createNumber("lifeOvPayRate", java.math.BigDecimal.class);

    public final NumberPath<java.math.BigDecimal> lifeSecondYearPayRate = createNumber("lifeSecondYearPayRate", java.math.BigDecimal.class);

    public final NumberPath<java.math.BigDecimal> lifeThirdYearPayRate = createNumber("lifeThirdYearPayRate", java.math.BigDecimal.class);

    public final StringPath modifier = createString("modifier");

    public final DateTimePath<java.time.LocalDateTime> modifyDate = createDateTime("modifyDate", java.time.LocalDateTime.class);

    public final NumberPath<java.math.BigDecimal> nonLifeAutoPayRate = createNumber("nonLifeAutoPayRate", java.math.BigDecimal.class);

    public final NumberPath<java.math.BigDecimal> nonLifeFirstPayRate = createNumber("nonLifeFirstPayRate", java.math.BigDecimal.class);

    public final NumberPath<java.math.BigDecimal> nonLifeMaintenancePayRate = createNumber("nonLifeMaintenancePayRate", java.math.BigDecimal.class);

    public final NumberPath<java.math.BigDecimal> nonLifeOvPayRate = createNumber("nonLifeOvPayRate", java.math.BigDecimal.class);

    public final StringPath positionCode = createString("positionCode");

    public final StringPath registrar = createString("registrar");

    public final StringPath remarks = createString("remarks");

    public final DateTimePath<java.time.LocalDateTime> systemDate = createDateTime("systemDate", java.time.LocalDateTime.class);

    public QCommissionPositionCode(String variable) {
        super(CommissionPositionCode.class, forVariable(variable));
    }

    public QCommissionPositionCode(Path<? extends CommissionPositionCode> path) {
        super(path.getType(), path.getMetadata());
    }

    public QCommissionPositionCode(PathMetadata metadata) {
        super(CommissionPositionCode.class, metadata);
    }

}

