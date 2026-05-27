
-- P_경리회계_인별지급파일 '201912','0000000007','','N','' 
-- P_경리회계_인별지급파일 '201912','0000000000','','Y',''

CREATE procedure [dbo].[P_경리회계_인별지급파일]
	@업적년월	varchar(6)  = '',   -- 수수료업적년월
	@점포코드	varchar(10) = '', 
	@사원코드  	varchar(10) = '',
	@퇴직자제외 char(1)='Y'	,
	@보류여부   varchar(10) = ''

as
   set nocount on;
                                       

set @사원코드 = isnull(@사원코드,'')
set @퇴직자제외 = isnull(@퇴직자제외,'')
set @보류여부 = isnull(@보류여부,'')
 
create table #tmp_rst(
업적일자     varchar(10) null,
지급일자     varchar(10) null,
주민번호     varchar(20) null,
은행코드     varchar(10) null,
은행명       varchar(100) null,
계좌번호     varchar(50) null,
예금주       varchar(50) null,
세전지급액   numeric(18,0) default 0,
소득세       numeric(18,0) default 0,
주민세       numeric(18,0) default 0,
부가세       numeric(18,0) default 0,
공급가액     numeric(18,0) default 0,
금액         numeric(18,0) default 0,
사원명       varchar(30) null,
사원코드     varchar(30) null,
재직구분     varchar(30) null, 
사업단명     varchar(80) null,
본부명       varchar(80) null, 
지점명       varchar(80) null,
센터명       varchar(80) null,
팀명         varchar(80) null,
보류여부     varchar(10) null,
보류사유     varchar(200) null,
)  
  

   IF (@퇴직자제외 = 'Y') begin  
        
		insert into #tmp_rst
		SELECT 업적년월 AS 업적일자, CONVERT(VARCHAR(10),DATEADD(MONTH,1,업적년월+'27'),112) AS 지급일자,
			   B.주민번호,C.은행코드,bk.NM_CODE 은행명, C.계좌번호, C.예금주,
			   A.세전지급액, A.소득세, A.주민세, A.부가세, CASE WHEN A.부가세 > 0 THEN A.세전지급액-A.부가세 ELSE 0 END AS 공급가액,
			   A.실지급액 AS 금액, B.사원명,A.사원코드, B.재직구분, OG.사업단명,  OG.본부명, OG.지점명, OG.센터명, OG.팀명 ,
			   case when left(D.보류종료일,6) >= @업적년월 then '1' else '0' end as 보류여부, 보류사유  
		  FROM 수수료집계_사원 A(NOLOCK)
		       inner join 사원마스터V B (NOLOCK) ON A.사원코드 = B.사원코드
			   --inner join F_ORG_TopDown_과거시점조직연동(@점포코드, @업적년월) OG on B.직상점포코드 = OG.점포코드 
			   inner join F_ORG_TopDown(@점포코드) OG on B.직상점포코드 = OG.점포코드 
			   LEFT OUTER JOIN 사원_계좌정보 C (NOLOCK) ON B.사원코드 = C.사원코드 and C.계좌구분 ='01' and @업적년월+'31' between C.시작일자 and C.종료일자 
			   left outer join SY_HRCODE bk(nolock) on bk.CD_CODE = C.은행코드 and bk.CL_CODE='SY24' 
			   left outer join Pay_보류자관리v D(nolock) on A.사원코드 = D.사원코드 and @업적년월 between left(D.보류시작일,6) and left(D.보류종료일,6) 
		 WHERE A.업적년월 = @업적년월   --BETWEEN LEFT(@시작일자,6) AND LEFT(@종료일자,6)
		   AND A.실지급액 <> 0
		   AND A.사원코드 LIKE @사원코드+'%' 
	       AND A.사원코드 NOT IN ('000000','130001','ADM1N')
		   AND B.재직구분 IN ('001','100','003','102')--('위촉','재직','후보자')
		   order by OG.순서3
		    
    end
	ELSE begin
	   insert into #tmp_rst
		SELECT 업적년월 AS 업적일자, CONVERT(VARCHAR(10),DATEADD(MONTH,1,업적년월+'27'),112) AS 지급일자,
			   B.주민번호,C.은행코드,bk.NM_CODE 은행명, C.계좌번호, C.예금주,
			   A.세전지급액, A.소득세, A.주민세, A.부가세, CASE WHEN A.부가세 > 0 THEN A.세전지급액-A.부가세 ELSE 0 END AS 공급가액,
			   A.실지급액 AS 금액, B.사원명,A.사원코드, B.재직구분, OG.사업단명,  OG.본부명, OG.지점명, OG.센터명, OG.팀명 ,
			   case when left(D.보류종료일,6) >= @업적년월 then '1' else '0' end as 보류여부, 보류사유  
		  FROM 수수료집계_사원 A(NOLOCK)
		       inner join 사원마스터V B (NOLOCK) ON A.사원코드 = B.사원코드
			   inner join F_ORG_TopDown(@점포코드) OG on B.직상점포코드 = OG.점포코드 
			  -- inner join F_ORG_TopDown_과거시점조직연동(@점포코드, @업적년월) OG on B.직상점포코드 = OG.점포코드 
			   LEFT OUTER JOIN 사원_계좌정보 C (NOLOCK) ON B.사원코드 = C.사원코드 and C.계좌구분 ='01' and @업적년월+'31' between C.시작일자 and C.종료일자 
			   left outer join SY_HRCODE bk(nolock) on bk.CD_CODE = C.은행코드 and bk.CL_CODE='SY24' 
			   left outer join Pay_보류자관리v D(nolock) on A.사원코드 = D.사원코드 and @업적년월 between left(D.보류시작일,6) and left(D.보류종료일,6) 
		 WHERE A.업적년월 = @업적년월   --BETWEEN LEFT(@시작일자,6) AND LEFT(@종료일자,6)
		   AND A.실지급액 <> 0
		   AND A.사원코드 LIKE @사원코드+'%' 
	       AND A.사원코드 NOT IN ('000000','130001','ADM1N')
		   -- AND B.재직구분 IN ('위촉','재직')
		   order by OG.순서3
		    
		    
     end

	   select * from  #tmp_rst where 보류여부 like @보류여부+'%'