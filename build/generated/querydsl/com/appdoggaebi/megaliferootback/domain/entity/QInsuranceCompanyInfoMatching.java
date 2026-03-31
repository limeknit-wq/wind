package com.appdoggaebi.megaliferootback.domain.entity;

import static com.querydsl.core.types.PathMetadataFactory.*;

import com.querydsl.core.types.dsl.*;

import com.querydsl.core.types.PathMetadata;
import javax.annotation.processing.Generated;
import com.querydsl.core.types.Path;
import com.querydsl.core.types.dsl.PathInits;


/**
 * QInsuranceCompanyInfoMatching is a Querydsl query type for InsuranceCompanyInfoMatching
 */
@Generated("com.querydsl.codegen.DefaultEntitySerializer")
public class QInsuranceCompanyInfoMatching extends EntityPathBase<InsuranceCompanyInfoMatching> {

    private static final long serialVersionUID = 981592770L;

    private static final PathInits INITS = PathInits.DIRECT2;

    public static final QInsuranceCompanyInfoMatching insuranceCompanyInfoMatching = new QInsuranceCompanyInfoMatching("insuranceCompanyInfoMatching");

    public final NumberPath<Integer> bottomExcludeRowCount = createNumber("bottomExcludeRowCount", Integer.class);

    public final StringPath businessType = createString("businessType");

    public final StringPath fileName = createString("fileName");

    public final QInsuranceCompanyCode insuranceCompany;

    public final StringPath internalTerm = createString("internalTerm");

    public final StringPath lastClosingDate = createString("lastClosingDate");

    public final StringPath partnerTerm = createString("partnerTerm");

    public final StringPath procedure = createString("procedure");

    public final StringPath remarks = createString("remarks");

    public final StringPath selection = createString("selection");

    public final NumberPath<Integer> serialNumber = createNumber("serialNumber", Integer.class);

    public final NumberPath<Integer> sheetCount = createNumber("sheetCount", Integer.class);

    public final StringPath sheetName = createString("sheetName");

    public final DateTimePath<java.time.LocalDateTime> systemDate = createDateTime("systemDate", java.time.LocalDateTime.class);

    public final NumberPath<Integer> topExcludeRowCount = createNumber("topExcludeRowCount", Integer.class);

    public QInsuranceCompanyInfoMatching(String variable) {
        this(InsuranceCompanyInfoMatching.class, forVariable(variable), INITS);
    }

    public QInsuranceCompanyInfoMatching(Path<? extends InsuranceCompanyInfoMatching> path) {
        this(path.getType(), path.getMetadata(), PathInits.getFor(path.getMetadata(), INITS));
    }

    public QInsuranceCompanyInfoMatching(PathMetadata metadata) {
        this(metadata, PathInits.getFor(metadata, INITS));
    }

    public QInsuranceCompanyInfoMatching(PathMetadata metadata, PathInits inits) {
        this(InsuranceCompanyInfoMatching.class, metadata, inits);
    }

    public QInsuranceCompanyInfoMatching(Class<? extends InsuranceCompanyInfoMatching> type, PathMetadata metadata, PathInits inits) {
        super(type, metadata, inits);
        this.insuranceCompany = inits.isInitialized("insuranceCompany") ? new QInsuranceCompanyCode(forProperty("insuranceCompany")) : null;
    }

}

