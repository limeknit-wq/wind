package com.appdoggaebi.megaliferootback.domain.entity;

import static com.querydsl.core.types.PathMetadataFactory.*;

import com.querydsl.core.types.dsl.*;

import com.querydsl.core.types.PathMetadata;
import javax.annotation.processing.Generated;
import com.querydsl.core.types.Path;


/**
 * QCommonCode is a Querydsl query type for CommonCode
 */
@Generated("com.querydsl.codegen.DefaultEntitySerializer")
public class QCommonCode extends EntityPathBase<CommonCode> {

    private static final long serialVersionUID = 1664832396L;

    public static final QCommonCode commonCode = new QCommonCode("commonCode");

    public final StringPath category1 = createString("category1");

    public final StringPath category2 = createString("category2");

    public final StringPath category3 = createString("category3");

    public final StringPath category4 = createString("category4");

    public final StringPath category5 = createString("category5");

    public final StringPath detailCode = createString("detailCode");

    public final StringPath detailName = createString("detailName");

    public final StringPath modifier = createString("modifier");

    public final StringPath registrar = createString("registrar");

    public final StringPath remarks = createString("remarks");

    public final StringPath representativeCode = createString("representativeCode");

    public final StringPath representativeName = createString("representativeName");

    public final DateTimePath<java.time.LocalDateTime> systemDate = createDateTime("systemDate", java.time.LocalDateTime.class);

    public QCommonCode(String variable) {
        super(CommonCode.class, forVariable(variable));
    }

    public QCommonCode(Path<? extends CommonCode> path) {
        super(path.getType(), path.getMetadata());
    }

    public QCommonCode(PathMetadata metadata) {
        super(CommonCode.class, metadata);
    }

}

