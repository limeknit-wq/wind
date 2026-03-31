package com.appdoggaebi.megaliferootback.domain.entity;

import static com.querydsl.core.types.PathMetadataFactory.*;

import com.querydsl.core.types.dsl.*;

import com.querydsl.core.types.PathMetadata;
import javax.annotation.processing.Generated;
import com.querydsl.core.types.Path;


/**
 * QTeam is a Querydsl query type for Team
 */
@Generated("com.querydsl.codegen.DefaultEntitySerializer")
public class QTeam extends EntityPathBase<Team> {

    private static final long serialVersionUID = 934385265L;

    public static final QTeam team = new QTeam("team");

    public final StringPath customerCode = createString("customerCode");

    public final StringPath detailAddress = createString("detailAddress");

    public final StringPath fax = createString("fax");

    public final StringPath licenseNumber = createString("licenseNumber");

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

    public final StringPath teamCode = createString("teamCode");

    public final StringPath teamName = createString("teamName");

    public final StringPath zipCode = createString("zipCode");

    public QTeam(String variable) {
        super(Team.class, forVariable(variable));
    }

    public QTeam(Path<? extends Team> path) {
        super(path.getType(), path.getMetadata());
    }

    public QTeam(PathMetadata metadata) {
        super(Team.class, metadata);
    }

}

