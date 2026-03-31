package com.appdoggaebi.megaliferootback.domain.entity;

import static com.querydsl.core.types.PathMetadataFactory.*;

import com.querydsl.core.types.dsl.*;

import com.querydsl.core.types.PathMetadata;
import javax.annotation.processing.Generated;
import com.querydsl.core.types.Path;


/**
 * QInsuranceCompanyCode is a Querydsl query type for InsuranceCompanyCode
 */
@Generated("com.querydsl.codegen.DefaultEntitySerializer")
public class QInsuranceCompanyCode extends EntityPathBase<InsuranceCompanyCode> {

    private static final long serialVersionUID = -1902798620L;

    public static final QInsuranceCompanyCode insuranceCompanyCode1 = new QInsuranceCompanyCode("insuranceCompanyCode1");

    public final StringPath insuranceCompanyCode = createString("insuranceCompanyCode");

    public final StringPath insuranceCompanyName = createString("insuranceCompanyName");

    public final StringPath insuranceCompanyType = createString("insuranceCompanyType");

    public final StringPath partnershipDate = createString("partnershipDate");

    public final StringPath registrar = createString("registrar");

    public final StringPath remarks = createString("remarks");

    public final DateTimePath<java.time.LocalDateTime> systemDate = createDateTime("systemDate", java.time.LocalDateTime.class);

    public QInsuranceCompanyCode(String variable) {
        super(InsuranceCompanyCode.class, forVariable(variable));
    }

    public QInsuranceCompanyCode(Path<? extends InsuranceCompanyCode> path) {
        super(path.getType(), path.getMetadata());
    }

    public QInsuranceCompanyCode(PathMetadata metadata) {
        super(InsuranceCompanyCode.class, metadata);
    }

}

