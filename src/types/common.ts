/** DtoCommonCode.java */
export interface CommonCode {
  representativeCode?: string;
  detailCode?: string;
  representativeName?: string;
  detailName?: string;
  category1?: string;
  category2?: string;
  category3?: string;
  category4?: string;
  category5?: string;
  category6?: string;
  gaUsageType?: string;
  remarks?: string;
}

/** DtoProductCode.java */
export interface ProductCode {
  serialNumber?: number;
  partnerCompanyCode?: string;
  productCode?: string;
  partnerProductCode?: string;
  productType?: string;
  productName?: string;
  representativeProductName?: string;
  insuranceTypeCode?: string;
  productMajorCategory?: string;
  productMiddleCategory?: string;
  productMinorCategory?: string;
  commissionCategory?: string;
  productAmount?: number;
  installment?: number;
  saleStartDate?: string;
  saleEndDate?: string;
  remarks?: string;
}
