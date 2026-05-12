package com.appdoggaebi.megaliferootback.fc.maps.address.service;

import com.appdoggaebi.megaliferootback.fc.maps.address.dto.AddressItem;
import com.appdoggaebi.megaliferootback.fc.maps.address.dto.AddressSearchResult;
import com.appdoggaebi.megaliferootback.fc.maps.client.CoordTransform;
import com.appdoggaebi.megaliferootback.fc.maps.client.JusoClient;
import com.appdoggaebi.megaliferootback.fc.maps.client.JusoCoordClient;
import com.appdoggaebi.megaliferootback.fc.maps.client.KakaoLocalClient;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Service;

import java.util.ArrayList;
import java.util.List;
import java.util.Map;

@Service
public class AddressService {

    private static final Logger log = LoggerFactory.getLogger(AddressService.class);

    private final JusoClient jusoClient;
    private final JusoCoordClient jusoCoordClient;
    private final KakaoLocalClient kakaoLocalClient;
    private final CoordTransform coordTransform;

    public AddressService(JusoClient jusoClient,
                          JusoCoordClient jusoCoordClient,
                          KakaoLocalClient kakaoLocalClient,
                          CoordTransform coordTransform) {
        this.jusoClient = jusoClient;
        this.jusoCoordClient = jusoCoordClient;
        this.kakaoLocalClient = kakaoLocalClient;
        this.coordTransform = coordTransform;
    }

    public AddressSearchResult search(String keyword, int currentPage, int countPerPage) {
        if (keyword == null || keyword.isBlank()) {
            throw new IllegalArgumentException("keyword 가 비어있음");
        }
        int page = currentPage > 0 ? currentPage : 1;
        int perPage = countPerPage > 0 ? Math.min(countPerPage, 100) : 10;

        Map<String, Object> raw = jusoClient.search(keyword, page, perPage);

        AddressSearchResult result = new AddressSearchResult();
        result.setCurrentPage(page);
        result.setCountPerPage(perPage);

        Map<String, Object> results = asMap(raw.get("results"));
        if (results == null) {
            result.setItems(List.of());
            return result;
        }
        Map<String, Object> common = asMap(results.get("common"));
        if (common != null) {
            String errorCode = asString(common.get("errorCode"));
            if (errorCode != null && !"0".equals(errorCode)) {
                result.setErrorMessage(asString(common.get("errorMessage")));
                result.setItems(List.of());
                return result;
            }
            result.setTotalCount(parseInt(common.get("totalCount")));
        }

        List<Map<String, Object>> juso = asList(results.get("juso"));
        List<AddressItem> items = new ArrayList<>();
        if (juso != null) {
            for (Map<String, Object> r : juso) {
                AddressItem it = new AddressItem();
                it.setZipNo(asString(r.get("zipNo")));
                it.setRoadAddr(asString(r.get("roadAddr")));
                it.setJibunAddr(asString(r.get("jibunAddr")));
                it.setBdNm(asString(r.get("bdNm")));
                items.add(it);
            }
        }
        result.setItems(items);
        return result;
    }

    /**
     * 단일 주소에 대해 좌표 부여.
     * 1차: juso 좌표검색 (정부 시스템 코드 매칭 → EPSG:5179 → WGS84 변환)
     * 2차: 카카오 로컬 geocode (자연어 매칭) — 폴백
     * 둘 다 실패 시 lat/lng=null 로 반환.
     */
    public AddressItem geocode(String address) {
        if (address == null || address.isBlank()) {
            throw new IllegalArgumentException("address 가 비어있음");
        }

        // 1차: juso
        AddressItem viaJuso = tryGeocodeViaJuso(address);
        if (viaJuso != null && viaJuso.getLat() != null && viaJuso.getLng() != null) {
            return viaJuso;
        }

        // 2차: 카카오 폴백
        AddressItem item = viaJuso != null ? viaJuso : initItemWithAddress(address);
        try {
            Map<String, Object> raw = kakaoLocalClient.geocode(address);
            List<Map<String, Object>> docs = asList(raw.get("documents"));
            if (docs == null || docs.isEmpty()) return item;
            Map<String, Object> first = docs.get(0);
            Double lng = parseDoubleN(first.get("x"));
            Double lat = parseDoubleN(first.get("y"));
            if (lng == null || lat == null) return item;
            item.setLng(lng);
            item.setLat(lat);
            Map<String, Object> roadAddress = asMap(first.get("road_address"));
            if (roadAddress != null) {
                if (item.getZipNo() == null) item.setZipNo(asString(roadAddress.get("zone_no")));
                if (item.getRoadAddr() == null) item.setRoadAddr(asString(roadAddress.get("address_name")));
                if (item.getBdNm() == null) item.setBdNm(asString(roadAddress.get("building_name")));
            }
            Map<String, Object> jibun = asMap(first.get("address"));
            if (jibun != null && item.getJibunAddr() == null) {
                item.setJibunAddr(asString(jibun.get("address_name")));
            }
        } catch (Exception e) {
            log.warn("kakao geocode 실패: {}", e.getMessage());
        }
        return item;
    }

    /**
     * juso addrLinkApi 로 코드 조회 → addrCoordApi 로 좌표 조회 → WGS84 변환.
     * 어느 단계든 실패 시 null. (성공해도 좌표 변환이 한국 영역 밖이면 좌표 null 상태로 부분 반환)
     */
    private AddressItem tryGeocodeViaJuso(String address) {
        try {
            Map<String, Object> linkRaw = jusoClient.search(address, 1, 1);
            Map<String, Object> results = asMap(linkRaw.get("results"));
            if (results == null) return null;
            Map<String, Object> common = asMap(results.get("common"));
            if (common != null) {
                String errorCode = asString(common.get("errorCode"));
                if (errorCode != null && !"0".equals(errorCode)) return null;
            }
            List<Map<String, Object>> juso = asList(results.get("juso"));
            if (juso == null || juso.isEmpty()) return null;
            Map<String, Object> first = juso.get(0);

            AddressItem item = new AddressItem();
            item.setZipNo(asString(first.get("zipNo")));
            item.setRoadAddr(asString(first.get("roadAddr")));
            item.setJibunAddr(asString(first.get("jibunAddr")));
            item.setBdNm(asString(first.get("bdNm")));

            // 좌표검색용 코드들 추출
            String admCd = asString(first.get("admCd"));
            String rnMgtSn = asString(first.get("rnMgtSn"));
            String udrtYn = asString(first.get("udrtYn"));
            String buldMnnm = asString(first.get("buldMnnm"));
            String buldSlno = asString(first.get("buldSlno"));
            if (admCd == null || rnMgtSn == null) return item; // 좌표 변환 불가 — 메타만

            Map<String, Object> coordRaw = jusoCoordClient.searchCoord(admCd, rnMgtSn, udrtYn, buldMnnm, buldSlno);
            Map<String, Object> coordResults = asMap(coordRaw.get("results"));
            if (coordResults == null) return item;
            Map<String, Object> coordCommon = asMap(coordResults.get("common"));
            if (coordCommon != null) {
                String errorCode = asString(coordCommon.get("errorCode"));
                if (errorCode != null && !"0".equals(errorCode)) return item;
            }
            List<Map<String, Object>> coordJuso = asList(coordResults.get("juso"));
            if (coordJuso == null || coordJuso.isEmpty()) return item;
            Map<String, Object> coordFirst = coordJuso.get(0);
            Double entX = parseDoubleN(coordFirst.get("entX"));
            Double entY = parseDoubleN(coordFirst.get("entY"));
            if (entX == null || entY == null) return item;

            double[] wgs = coordTransform.tm5179ToWgs84(entX, entY);
            if (wgs == null) return item;
            item.setLng(wgs[0]);
            item.setLat(wgs[1]);
            return item;
        } catch (Exception e) {
            log.warn("juso 좌표검색 실패: {}", e.getMessage());
            return null;
        }
    }

    private AddressItem initItemWithAddress(String address) {
        AddressItem item = new AddressItem();
        item.setRoadAddr(address);
        return item;
    }

    private static Double parseDoubleN(Object o) {
        if (o == null) return null;
        try { return Double.parseDouble(o.toString()); } catch (Exception e) { return null; }
    }

    @SuppressWarnings("unchecked")
    private static Map<String, Object> asMap(Object o) {
        return o instanceof Map ? (Map<String, Object>) o : null;
    }

    @SuppressWarnings("unchecked")
    private static List<Map<String, Object>> asList(Object o) {
        return o instanceof List ? (List<Map<String, Object>>) o : null;
    }

    private static String asString(Object o) {
        return o == null ? null : o.toString();
    }

    private static int parseInt(Object o) {
        if (o == null) return 0;
        try { return Integer.parseInt(o.toString()); } catch (Exception e) { return 0; }
    }

    private static Double parseDouble(Object o) {
        if (o == null) return null;
        try { return Double.parseDouble(o.toString()); } catch (Exception e) { return null; }
    }
}
