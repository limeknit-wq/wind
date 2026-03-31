package com.appdoggaebi.megaliferootback.domain.entity;

import static com.querydsl.core.types.PathMetadataFactory.*;

import com.querydsl.core.types.dsl.*;

import com.querydsl.core.types.PathMetadata;
import javax.annotation.processing.Generated;
import com.querydsl.core.types.Path;


/**
 * QPositionCode is a Querydsl query type for PositionCode
 */
@Generated("com.querydsl.codegen.DefaultEntitySerializer")
public class QPositionCode extends EntityPathBase<PositionCode> {

    private static final long serialVersionUID = -1740636470L;

    public static final QPositionCode positionCode1 = new QPositionCode("positionCode1");

    public final StringPath authorityName = createString("authorityName");

    public final NumberPath<Double> paymentRate = createNumber("paymentRate", Double.class);

    public final StringPath positionCode = createString("positionCode");

    public final StringPath positionName = createString("positionName");

    public final StringPath remarks = createString("remarks");

    public final DateTimePath<java.time.LocalDateTime> systemDate = createDateTime("systemDate", java.time.LocalDateTime.class);

    public QPositionCode(String variable) {
        super(PositionCode.class, forVariable(variable));
    }

    public QPositionCode(Path<? extends PositionCode> path) {
        super(path.getType(), path.getMetadata());
    }

    public QPositionCode(PathMetadata metadata) {
        super(PositionCode.class, metadata);
    }

}

