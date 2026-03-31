package com.appdoggaebi.megaliferootback.domain.entity;

import static com.querydsl.core.types.PathMetadataFactory.*;

import com.querydsl.core.types.dsl.*;

import com.querydsl.core.types.PathMetadata;
import javax.annotation.processing.Generated;
import com.querydsl.core.types.Path;
import com.querydsl.core.types.dsl.PathInits;


/**
 * QProductCode is a Querydsl query type for ProductCode
 */
@Generated("com.querydsl.codegen.DefaultEntitySerializer")
public class QProductCode extends EntityPathBase<ProductCode> {

    private static final long serialVersionUID = 528846056L;

    private static final PathInits INITS = PathInits.DIRECT2;

    public static final QProductCode productCode1 = new QProductCode("productCode1");

    public final NumberPath<Integer> installment = createNumber("installment", Integer.class);

    public final QInsuranceCompanyCode insuranceCompanyCode;

    public final StringPath majorCategory = createString("majorCategory");

    public final StringPath middleCategory = createString("middleCategory");

    public final StringPath minorCategory = createString("minorCategory");

    public final StringPath modifier = createString("modifier");

    public final NumberPath<Integer> productAmount = createNumber("productAmount", Integer.class);

    public final StringPath productCode = createString("productCode");

    public final StringPath productName = createString("productName");

    public final StringPath registrar = createString("registrar");

    public final StringPath remarks = createString("remarks");

    public final StringPath saleEndDate = createString("saleEndDate");

    public final StringPath saleStartDate = createString("saleStartDate");

    public final NumberPath<Integer> serialNumber = createNumber("serialNumber", Integer.class);

    public final DateTimePath<java.time.LocalDateTime> systemDate = createDateTime("systemDate", java.time.LocalDateTime.class);

    public QProductCode(String variable) {
        this(ProductCode.class, forVariable(variable), INITS);
    }

    public QProductCode(Path<? extends ProductCode> path) {
        this(path.getType(), path.getMetadata(), PathInits.getFor(path.getMetadata(), INITS));
    }

    public QProductCode(PathMetadata metadata) {
        this(metadata, PathInits.getFor(metadata, INITS));
    }

    public QProductCode(PathMetadata metadata, PathInits inits) {
        this(ProductCode.class, metadata, inits);
    }

    public QProductCode(Class<? extends ProductCode> type, PathMetadata metadata, PathInits inits) {
        super(type, metadata, inits);
        this.insuranceCompanyCode = inits.isInitialized("insuranceCompanyCode") ? new QInsuranceCompanyCode(forProperty("insuranceCompanyCode")) : null;
    }

}

