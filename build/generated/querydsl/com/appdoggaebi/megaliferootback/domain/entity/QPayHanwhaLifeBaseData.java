package com.appdoggaebi.megaliferootback.domain.entity;

import static com.querydsl.core.types.PathMetadataFactory.*;

import com.querydsl.core.types.dsl.*;

import com.querydsl.core.types.PathMetadata;
import javax.annotation.processing.Generated;
import com.querydsl.core.types.Path;


/**
 * QPayHanwhaLifeBaseData is a Querydsl query type for PayHanwhaLifeBaseData
 */
@Generated("com.querydsl.codegen.DefaultEntitySerializer")
public class QPayHanwhaLifeBaseData extends EntityPathBase<PayHanwhaLifeBaseData> {

    private static final long serialVersionUID = 2098643718L;

    public static final QPayHanwhaLifeBaseData payHanwhaLifeBaseData = new QPayHanwhaLifeBaseData("payHanwhaLifeBaseData");

    public final StringPath category = createString("category");

    public final StringPath closingDate = createString("closingDate");

    public final NumberPath<java.math.BigDecimal> gradeGbRate = createNumber("gradeGbRate", java.math.BigDecimal.class);

    public final NumberPath<java.math.BigDecimal> maintenancePb1Rate = createNumber("maintenancePb1Rate", java.math.BigDecimal.class);

    public final NumberPath<java.math.BigDecimal> maintenancePb2Rate = createNumber("maintenancePb2Rate", java.math.BigDecimal.class);

    public final NumberPath<java.math.BigDecimal> productivityPdbRate = createNumber("productivityPdbRate", java.math.BigDecimal.class);

    public QPayHanwhaLifeBaseData(String variable) {
        super(PayHanwhaLifeBaseData.class, forVariable(variable));
    }

    public QPayHanwhaLifeBaseData(Path<? extends PayHanwhaLifeBaseData> path) {
        super(path.getType(), path.getMetadata());
    }

    public QPayHanwhaLifeBaseData(PathMetadata metadata) {
        super(PayHanwhaLifeBaseData.class, metadata);
    }

}

