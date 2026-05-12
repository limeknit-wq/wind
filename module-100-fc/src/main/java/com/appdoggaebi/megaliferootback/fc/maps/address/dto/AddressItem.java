package com.appdoggaebi.megaliferootback.fc.maps.address.dto;

/**
 * 정규화된 주소 1건. 검색 결과 항목 + 지오코딩 후 좌표 포함 가능.
 */
public class AddressItem {

    private String zipNo;       // 우편번호
    private String roadAddr;    // 도로명주소
    private String jibunAddr;   // 지번주소
    private String bdNm;        // 건물명
    private Double lng;         // 카카오 x (경도)
    private Double lat;         // 카카오 y (위도)

    public String getZipNo() { return zipNo; }
    public void setZipNo(String zipNo) { this.zipNo = zipNo; }

    public String getRoadAddr() { return roadAddr; }
    public void setRoadAddr(String roadAddr) { this.roadAddr = roadAddr; }

    public String getJibunAddr() { return jibunAddr; }
    public void setJibunAddr(String jibunAddr) { this.jibunAddr = jibunAddr; }

    public String getBdNm() { return bdNm; }
    public void setBdNm(String bdNm) { this.bdNm = bdNm; }

    public Double getLng() { return lng; }
    public void setLng(Double lng) { this.lng = lng; }

    public Double getLat() { return lat; }
    public void setLat(Double lat) { this.lat = lat; }
}
