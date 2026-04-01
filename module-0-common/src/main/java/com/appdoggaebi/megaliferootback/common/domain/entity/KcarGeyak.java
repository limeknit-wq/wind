package com.appdoggaebi.megaliferootback.common.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "kcar_geyak")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class KcarGeyak {

    @Id
    @Column(name = "uid", length = 50)
    private String uid;

    @Column(name = "idx")
    private Long idx;

    @Column(name = "req_uid", length = 50)
    private String reqUid;

    @Column(name = "mebr_code", length = 30)
    private String mebrCode;

    @Column(name = "cuid", length = 30)
    private String cuid;

    @Column(name = "p_name", length = 50)
    private String pName;

    @Column(name = "p_jumin", columnDefinition = "varbinary(100)")
    private byte[] pJumin;

    @Column(name = "p_fax", columnDefinition = "varbinary(100)")
    private byte[] pFax;

    @Column(name = "p_tel", columnDefinition = "varbinary(100)")
    private byte[] pTel;

    @Column(name = "p_hp", columnDefinition = "varbinary(100)")
    private byte[] pHp;

    @Column(name = "marriage_yn", length = 1)
    private String marriageYn;

    @Column(name = "p_email1", length = 250)
    private String pEmail1;

    @Column(name = "p_email2", length = 250)
    private String pEmail2;

    @Column(name = "p_zip", length = 7)
    private String pZip;

    @Column(name = "p_addr1", length = 500)
    private String pAddr1;

    @Column(name = "p_addr2", length = 1000)
    private String pAddr2;

    @Column(name = "g_name", length = 50)
    private String gName;

    @Column(name = "g_jumin", columnDefinition = "varbinary(100)")
    private byte[] gJumin;

    @Column(name = "g_tel", columnDefinition = "varbinary(100)")
    private byte[] gTel;

    @Column(name = "g_hp", columnDefinition = "varbinary(100)")
    private byte[] gHp;

    @Column(name = "g_fax", columnDefinition = "varbinary(100)")
    private byte[] gFax;

    @Column(name = "g_email1", length = 250)
    private String gEmail1;

    @Column(name = "g_email2", length = 250)
    private String gEmail2;

    @Column(name = "g_zip", length = 7)
    private String gZip;

    @Column(name = "g_addr1", length = 500)
    private String gAddr1;

    @Column(name = "g_addr2", length = 1000)
    private String gAddr2;

    @Column(name = "datacheck")
    private Integer datacheck;

    @Column(name = "car_no", length = 20)
    private String carNo;

    @Column(name = "car_code", length = 7)
    private String carCode;

    @Column(name = "car_kind", length = 50)
    private String carKind;

    @Column(name = "car_name", length = 250)
    private String carName;

    @Column(name = "car_cc", length = 50)
    private String carCc;

    @Column(name = "car_year", length = 50)
    private String carYear;

    @Column(name = "car_price")
    private Integer carPrice;

    @Column(name = "bupum", length = 1000)
    private String bupum;

    @Column(name = "bupum_all", length = 1000)
    private String bupumAll;

    @Column(name = "bupum_sum_price", length = 5)
    private String bupumSumPrice;

    @Column(name = "bupum_price", length = 4)
    private String bupumPrice;

    @Column(name = "bupum1_code", length = 3)
    private String bupum1Code;

    @Column(name = "bupum2_code", length = 3)
    private String bupum2Code;

    @Column(name = "bupum3_code", length = 3)
    private String bupum3Code;

    @Column(name = "bupum4_code", length = 3)
    private String bupum4Code;

    @Column(name = "bupum1_price", length = 4)
    private String bupum1Price;

    @Column(name = "bupum2_price", length = 4)
    private String bupum2Price;

    @Column(name = "bupum3_price", length = 4)
    private String bupum3Price;

    @Column(name = "bupum4_price", length = 4)
    private String bupum4Price;

    @Column(name = "lbu_price")
    private Integer lbuPrice;

    @Column(name = "total_price")
    private Integer totalPrice;

    @Column(name = "outset", length = 10)
    private String outset;

    @Column(name = "outset_db", length = 10)
    private String outsetDb;

    @Column(name = "start_day", length = 50)
    private String startDay;

    @Column(name = "end_day", length = 50)
    private String endDay;

    @Column(name = "bumwi", length = 50)
    private String bumwi;

    @Column(name = "age", length = 50)
    private String age;

    @Column(name = "sports_car", length = 2)
    private String sportsCar;

    @Column(name = "car_bun", length = 50)
    private String carBun;

    @Column(name = "childdrive", length = 50)
    private String childdrive;

    @Column(name = "chu_name1", length = 50)
    private String chuName1;

    @Column(name = "chu_jumin1", columnDefinition = "varbinary(100)")
    private byte[] chuJumin1;

    @Column(name = "chu_gwn2", length = 50)
    private String chuGwn2;

    @Column(name = "chu_name2", length = 50)
    private String chuName2;

    @Column(name = "chu_jumin2", columnDefinition = "varbinary(100)")
    private byte[] chuJumin2;

    @Column(name = "chu_gwn3", length = 50)
    private String chuGwn3;

    @Column(name = "chu_name3", length = 50)
    private String chuName3;

    @Column(name = "chu_jumin3", columnDefinition = "varbinary(100)")
    private byte[] chuJumin3;

    @Column(name = "halin", length = 10)
    private String halin;

    @Column(name = "galib_year", length = 50)
    private String galibYear;

    @Column(name = "guipcarrer_car", length = 2)
    private String guipcarrerCar;

    @Column(name = "db_guipcarrer_car", length = 2)
    private String dbGuipcarrerCar;

    @Column(name = "s_guipcarrer_car", length = 2)
    private String sGuipcarrerCar;

    @Column(name = "specialrate", length = 50)
    private String specialrate;

    @Column(name = "ss_b3", length = 50)
    private String ssB3;

    @Column(name = "r_acscr", columnDefinition = "char(50)")
    private String rAcscr;

    @Column(name = "lawrate", length = 50)
    private String lawrate;

    @Column(name = "usang_gubun", length = 50)
    private String usangGubun;

    @Column(name = "usang", length = 50)
    private String usang;

    @Column(name = "tuk_1", length = 50)
    private String tuk1;

    @Column(name = "tuk_2", length = 50)
    private String tuk2;

    @Column(name = "dein1", length = 50)
    private String dein1;

    @Column(name = "dein2", length = 50)
    private String dein2;

    @Column(name = "demul", length = 50)
    private String demul;

    @Column(name = "jasin", length = 50)
    private String jasin;

    @Column(name = "mubo", length = 50)
    private String mubo;

    @Column(name = "jacha", length = 50)
    private String jacha;

    @Column(name = "gingub", length = 50)
    private String gingub;

    @Column(name = "policyno", length = 15)
    private String policyno;

    @Column(name = "tk_date", length = 10)
    private String tkDate;

    @Column(name = "regidate")
    private LocalDateTime regidate;

    @Column(name = "url", length = 20)
    private String url;

    @Column(name = "input_name", length = 50)
    private String inputName;

    @Column(name = "input_id", length = 50)
    private String inputId;

    @Column(name = "up_name", length = 50)
    private String upName;

    @Column(name = "up_id", length = 50)
    private String upId;

    @Column(name = "bunnap", length = 50)
    private String bunnap;

    @Column(name = "abs1", length = 2)
    private String abs1;

    @Column(name = "airbag", length = 2)
    private String airbag;

    @Column(name = "auto", length = 2)
    private String auto;

    @Column(name = "steal", length = 2)
    private String steal;

    @Column(name = "scc", length = 2)
    private String scc;

    @Column(name = "acscr", length = 4)
    private String acscr;

    @Column(name = "specialrate1", length = 2)
    private String specialrate1;

    @Column(name = "cargrade", length = 2)
    private String cargrade;

    @Column(name = "baegicode", length = 5)
    private String baegicode;

    @Column(name = "people_num", length = 10)
    private String peopleNum;

    @Column(name = "bbox", length = 2)
    private String bbox;

    @Column(name = "etc", length = 1000)
    private String etc;

    @Column(name = "idate_to", columnDefinition = "char(8)")
    private String idateTo;

    @Column(name = "dangi_gbn", columnDefinition = "char(1)")
    private String dangiGbn;

    @Column(name = "baegicode_sel", length = 100)
    private String baegicodeSel;

    @Column(name = "muljuk", length = 50)
    private String muljuk;

    @Column(name = "del_yn", length = 1)
    private String delYn;

    @Column(name = "inscompany", length = 20)
    private String inscompany;

    @Column(name = "bojong", length = 50)
    private String bojong;

    @Column(name = "geyak_date", length = 50)
    private String geyakDate;

    @Column(name = "j_number", length = 50)
    private String jNumber;

    @Column(name = "total_insprice")
    private Integer totalInsprice;

    @Column(name = "one_insprice")
    private Integer oneInsprice;

    @Column(name = "mulgun", length = 1)
    private String mulgun;

    @Column(name = "japil", length = 1)
    private String japil;

    @Column(name = "gita")
    private Integer gita;

    @Column(name = "japli_1", length = 1)
    private String japli1;

    @Column(name = "japli_2", length = 1)
    private String japli2;

    @Column(name = "japli_3", length = 1)
    private String japli3;

    @Column(name = "MEMO", length = 1000)
    private String memo;

    @Column(name = "del_id", length = 50)
    private String delId;

    @Column(name = "del_name", length = 50)
    private String delName;

    @Column(name = "del_date")
    private LocalDateTime delDate;

    @Column(name = "tk_del_date", length = 50)
    private String tkDelDate;

    @Column(name = "geyak_status", length = 1)
    private String geyakStatus;

    @Column(name = "db_jeep", length = 1)
    private String dbJeep;

    @Column(name = "mz_jeep", length = 1)
    private String mzJeep;

    @Column(name = "hg_jeep", columnDefinition = "char(1)")
    private String hgJeep;

    @Column(name = "hibrid", length = 1)
    private String hibrid;

    @Column(name = "lawrate1", length = 4)
    private String lawrate1;

    @Column(name = "im_car_num", length = 50)
    private String imCarNum;

    @Column(name = "upmu", columnDefinition = "char(1)")
    private String upmu;

    @Column(name = "ge_gwn", length = 50)
    private String geGwn;

    @Column(name = "bupum1", length = 1000)
    private String bupum1;

    @Column(name = "gongdong", length = 1)
    private String gongdong;

    @Column(name = "topcar_gbn", length = 1)
    private String topcarGbn;

    @Column(name = "lockexcept_gbn", length = 1)
    private String lockexceptGbn;

    @Column(name = "lockexcept_gbn_ss", length = 1)
    private String lockexceptGbnSs;

    @Column(name = "faith", length = 1)
    private String faith;

    @Column(name = "lockexcept_gbn_db", length = 1)
    private String lockexceptGbnDb;

    @Column(name = "etc_gan", length = 1)
    private String etcGan;

    @Column(name = "bluelink", length = 1)
    private String bluelink;

    @Column(name = "ss_special", length = 50)
    private String ssSpecial;

    @Column(name = "user_code", length = 50)
    private String userCode;

    @Column(name = "sawonname", length = 50)
    private String sawonname;

    @Column(name = "hd_special", length = 5)
    private String hdSpecial;

    @Column(name = "acscr2")
    private Integer acscr2;

    @Column(name = "lockexcept_gbn_dy", length = 1)
    private String lockexceptGbnDy;

    @Column(name = "gong_gbn", length = 1)
    private String gongGbn;

    @Column(name = "noaccigbn_ss", columnDefinition = "char(1)")
    private String noaccigbnSs;

    @Column(name = "noaccigbn", columnDefinition = "char(1)")
    private String noaccigbn;

    @Column(name = "noaccigbn_dh", columnDefinition = "char(1)")
    private String noaccigbnDh;

    @Column(name = "caronly_bosang", columnDefinition = "char(1)")
    private String caronlyBosang;

    @Column(name = "jong_p_name", length = 50)
    private String jongPName;

    @Column(name = "jong_p_jumin", columnDefinition = "varbinary(100)")
    private byte[] jongPJumin;

    @Column(name = "acciPoint", length = 10)
    private String acciPoint;

    @Column(name = "acciPoint_1", length = 3)
    private String accipoint1;

    @Column(name = "carcount", length = 1)
    private String carcount;

    @Column(name = "lpg_gbn", columnDefinition = "char(1)")
    private String lpgGbn;

}