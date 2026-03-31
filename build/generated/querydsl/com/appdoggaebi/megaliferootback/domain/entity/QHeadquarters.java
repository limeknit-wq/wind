package com.appdoggaebi.megaliferootback.domain.entity;

import static com.querydsl.core.types.PathMetadataFactory.*;

import com.querydsl.core.types.dsl.*;

import com.querydsl.core.types.PathMetadata;
import javax.annotation.processing.Generated;
import com.querydsl.core.types.Path;


/**
 * QHeadquarters is a Querydsl query type for Headquarters
 */
@Generated("com.querydsl.codegen.DefaultEntitySerializer")
public class QHeadquarters extends EntityPathBase<Headquarters> {

    private static final long serialVersionUID = -1563057861L;

    public static final QHeadquarters headquarters = new QHeadquarters("headquarters");

    public final StringPath customerCode = createString("customerCode");

    public final StringPath detailAddress = createString("detailAddress");

    public final StringPath fax = createString("fax");

    public final StringPath headquartersCode = createString("headquartersCode");

    public final StringPath headquartersName = createString("headquartersName");

    public final StringPath headquartersType = createString("headquartersType");

    public final StringPath manager1 = createString("manager1");

    public final StringPath manager2 = createString("manager2");

    public final StringPath manager3 = createString("manager3");

    public final StringPath operationEndDate = createString("operationEndDate");

    public final StringPath operationStartDate = createString("operationStartDate");

    public final StringPath phoneNumber = createString("phoneNumber");

    public final StringPath recruitingEmployee = createString("recruitingEmployee");

    public final StringPath registrar = createString("registrar");

    public final StringPath remarks = createString("remarks");

    public final StringPath serialNumber = createString("serialNumber");

    public final DateTimePath<java.time.LocalDateTime> systemDate = createDateTime("systemDate", java.time.LocalDateTime.class);

    public final StringPath upperOrganizationCode = createString("upperOrganizationCode");

    public final StringPath zipCode = createString("zipCode");

    public QHeadquarters(String variable) {
        super(Headquarters.class, forVariable(variable));
    }

    public QHeadquarters(Path<? extends Headquarters> path) {
        super(path.getType(), path.getMetadata());
    }

    public QHeadquarters(PathMetadata metadata) {
        super(Headquarters.class, metadata);
    }

}

