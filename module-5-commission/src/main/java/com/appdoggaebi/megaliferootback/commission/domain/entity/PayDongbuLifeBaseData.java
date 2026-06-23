package com.appdoggaebi.megaliferootback.commission.domain.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import lombok.AccessLevel;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "Pay_동부생명_기초자료")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class PayDongbuLifeBaseData {

    @Id
    @Column(name = "업적년월", length = 6)
    private String performanceMonth;

    @Column(name = "판매촉진지급율", precision = 10, scale = 4)
    private BigDecimal salesPaymentRate;

    @Column(name = "성과보너스지급율", precision = 10, scale = 4)
    private BigDecimal performanceBonusPaymentRate;

    @Column(name = "임차지원지급율", precision = 10, scale = 4)
    private BigDecimal PaymentRate;

    @Column(name = "사무지원지급율", precision = 10, scale = 4)
    private BigDecimal PaymentRate2;

    @Column(name = "수정자", length = 20)
    private String modifier;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

    @Column(name = "등록자", length = 20)
    private String registrar;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

}