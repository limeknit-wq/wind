package com.appdoggaebi.megaliferootback.system.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "IS_ORIGINCONTACT_HISTORY")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(IsORIGINCONTACTHISTORY.Id.class)
public class IsORIGINCONTACTHISTORY {

    @jakarta.persistence.Id
    @Column(name = "CONTACTNO", length = 20)
    private String contactno;

    @jakarta.persistence.Id
    @Column(name = "CONTACTDT", length = 8)
    private String contactdt;

    @jakarta.persistence.Id
    @Column(name = "JOINCODE", length = 20)
    private String joincode;

    @jakarta.persistence.Id
    @Column(name = "DELEGATEMPNO", length = 10)
    private String delegatempno;

    @jakarta.persistence.Id
    @Column(name = "DELEGATEMPNM", length = 30)
    private String delegatempnm;

    @jakarta.persistence.Id
    @Column(name = "ORIGINEMPNO", length = 10)
    private String originempno;

    @jakarta.persistence.Id
    @Column(name = "ORIGINEMPNM", length = 30)
    private String originempnm;

    @jakarta.persistence.Id
    @Column(name = "RCVJOINCODE", length = 20)
    private String rcvjoincode;

    @jakarta.persistence.Id
    @Column(name = "RCVEMPNO", length = 10)
    private String rcvempno;

    @jakarta.persistence.Id
    @Column(name = "RCVEMPNM", length = 30)
    private String rcvempnm;

    @jakarta.persistence.Id
    @Column(name = "INSURANCEFEE")
    private Long insurancefee;

    @jakarta.persistence.Id
    @Column(name = "MODIFY_RATE", precision = 10, scale = 4)
    private BigDecimal modifyRate;

    @jakarta.persistence.Id
    @Column(name = "FIRSTYEARAMT")
    private Long firstyearamt;

    @jakarta.persistence.Id
    @Column(name = "SECONDYEARAMT")
    private Long secondyearamt;

    @jakarta.persistence.Id
    @Column(name = "THIRDYEARAMT")
    private Long thirdyearamt;

    @jakarta.persistence.Id
    @Column(name = "CONVERTFEE")
    private Long convertfee;

    @jakarta.persistence.Id
    @Column(name = "CDELEGATEMPNO", length = 10)
    private String cdelegatempno;

    @jakarta.persistence.Id
    @Column(name = "CDELEGATEMPNM", length = 30)
    private String cdelegatempnm;

    @jakarta.persistence.Id
    @Column(name = "CORIGINEMPNO", length = 10)
    private String coriginempno;

    @jakarta.persistence.Id
    @Column(name = "CORIGINEMPNM", length = 30)
    private String coriginempnm;

    @jakarta.persistence.Id
    @Column(name = "CRCVJOINCODE", length = 20)
    private String crcvjoincode;

    @jakarta.persistence.Id
    @Column(name = "CRCVEMPNO", length = 10)
    private String crcvempno;

    @jakarta.persistence.Id
    @Column(name = "CRCVEMPNM", length = 30)
    private String crcvempnm;

    @jakarta.persistence.Id
    @Column(name = "CINSURANCEFEE")
    private Long cinsurancefee;

    @jakarta.persistence.Id
    @Column(name = "CMODIFY_RATE", precision = 10, scale = 4)
    private BigDecimal cmodifyRate;

    @jakarta.persistence.Id
    @Column(name = "CFIRSTYEARAMT")
    private Long cfirstyearamt;

    @jakarta.persistence.Id
    @Column(name = "CSECONDYEARAMT")
    private Long csecondyearamt;

    @jakarta.persistence.Id
    @Column(name = "CTHIRDYEARAMT")
    private Long cthirdyearamt;

    @jakarta.persistence.Id
    @Column(name = "CCONVERTFEE")
    private Long cconvertfee;

    @jakarta.persistence.Id
    @Column(name = "NO_REGIST", length = 50)
    private String noRegist;

    @jakarta.persistence.Id
    @Column(name = "DT_REGIST")
    private LocalDateTime dtRegist;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String contactno;
        private String contactdt;
        private String joincode;
        private String delegatempno;
        private String delegatempnm;
        private String originempno;
        private String originempnm;
        private String rcvjoincode;
        private String rcvempno;
        private String rcvempnm;
        private Long insurancefee;
        private BigDecimal modifyRate;
        private Long firstyearamt;
        private Long secondyearamt;
        private Long thirdyearamt;
        private Long convertfee;
        private String cdelegatempno;
        private String cdelegatempnm;
        private String coriginempno;
        private String coriginempnm;
        private String crcvjoincode;
        private String crcvempno;
        private String crcvempnm;
        private Long cinsurancefee;
        private BigDecimal cmodifyRate;
        private Long cfirstyearamt;
        private Long csecondyearamt;
        private Long cthirdyearamt;
        private Long cconvertfee;
        private String noRegist;
        private LocalDateTime dtRegist;
    }
}