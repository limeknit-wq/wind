package com.appdoggaebi.megaliferootback.fc.maps.client;

import org.locationtech.proj4j.CRSFactory;
import org.locationtech.proj4j.CoordinateReferenceSystem;
import org.locationtech.proj4j.CoordinateTransform;
import org.locationtech.proj4j.CoordinateTransformFactory;
import org.locationtech.proj4j.ProjCoordinate;
import org.springframework.stereotype.Component;

/**
 * juso 좌표검색 응답의 entX/entY 는 EPSG:5179 (GRS80 한국 TM 중부) 좌표.
 * 카카오 지도 SDK / T맵 API 가 사용하는 WGS84 (EPSG:4326) 로 변환.
 *
 * proj4j 는 thread-safe (factory/transform instance 재사용 가능).
 */
@Component
public class CoordTransform {

    private static final CoordinateTransformFactory FACTORY = new CoordinateTransformFactory();
    private static final CRSFactory CRS_FACTORY = new CRSFactory();

    private final CoordinateTransform tm5179ToWgs84;

    // proj4j 의 EPSG 데이터셋 의존성 없이 동작하도록 proj4 정의 문자열로 직접 등록.
    private static final String EPSG_5179_DEF =
            "+proj=tmerc +lat_0=38 +lon_0=127.5 +k=0.9996 +x_0=1000000 +y_0=2000000 +ellps=GRS80 +units=m +no_defs";
    private static final String EPSG_4326_DEF = "+proj=longlat +datum=WGS84 +no_defs";

    public CoordTransform() {
        CoordinateReferenceSystem from = CRS_FACTORY.createFromParameters("EPSG:5179", EPSG_5179_DEF);
        CoordinateReferenceSystem to = CRS_FACTORY.createFromParameters("EPSG:4326", EPSG_4326_DEF);
        this.tm5179ToWgs84 = FACTORY.createTransform(from, to);
    }

    /**
     * EPSG:5179 (entX, entY) → WGS84 (lng, lat).
     * 결과 좌표가 한국 영역(33~39N, 124~132E) 밖이면 null 반환.
     */
    public double[] tm5179ToWgs84(double entX, double entY) {
        ProjCoordinate src = new ProjCoordinate(entX, entY);
        ProjCoordinate dst = new ProjCoordinate();
        synchronized (this) {
            tm5179ToWgs84.transform(src, dst);
        }
        double lng = dst.x;
        double lat = dst.y;
        if (lat < 33 || lat > 39 || lng < 124 || lng > 132) return null;
        return new double[] { lng, lat };
    }
}
