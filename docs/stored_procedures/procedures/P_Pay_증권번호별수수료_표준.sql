
-- 신전산 MegaNet 반영 완료 

-- P_Pay_증권번호별수수료_표준 '20150630','','00000','0000001','00000','00000','','전체','','생보'
-- P_Pay_증권번호별수수료_표준 '20180831','','00000','0000013','00000','00000','00000','전체','','전체'
-- P_Pay_증권번호별수수료_표준 '202001','','isr122','','','','','전체','',''

-- exec P_Pay_증권번호별수수료_표준 '202103','','','0000000000','','','','','전체','',''
CREATE proc [dbo].[P_Pay_증권번호별수수료_표준]
  @마감년월	  varchar(8)  ='',
  @사원코드	  varchar(15) ='',
  @제휴사	  varchar(15) ='',
  @본부코드	  varchar(15) ='',
  @지사코드	  varchar(15) ='',
  @지점코드	  varchar(15) ='',
  @센터코드	  varchar(15) ='',
  @팀코드	  varchar(15) ='',
  @구분		  varchar(10) ='',
  @증권번호   varchar(30) ='',
  @제휴사구분 varchar(10) =''    --전체,생보/손보

as 
BEGIN

SET NOCOUNT ON;

 SET @제휴사구분 = CASE WHEN @제휴사구분 = 'L' THEN '생보'
						WHEN @제휴사구분 = 'N' THEN '손보'
						ELSE @제휴사구분
				   END

 if (@마감년월 < '201901') begin
    exec P_Pay_증권번호별수수료_표준_2018 @마감년월,@사원코드,@제휴사,@본부코드,@지사코드,@지점코드,@센터코드,@구분,@증권번호,@제휴사구분
 end
 else begin

    CREATE TABLE #결과(
      수령사원코드	     varchar(20) NULL,
      수령사원명	     varchar(50) NULL,
      모집사원		     varchar(1)  NULL,
      사업단명		     varchar(100) NULL,
      본부명		     varchar(100) NULL,
      지점명		     varchar(100) NULL,
      센터명			 varchar(100) NULL,
	  팀명			     varchar(100) NULL,
      증권번호		     varchar(50) NULL,
      상품구분		     varchar(50) NULL,
      상품명		     varchar(200) NULL,
      계약일자		     varchar(10)  NULL,
      제휴사명		     varchar(30) NULL,
      계약자명		     varchar(100) NULL,
      납입방법		     varchar(20)  NULL,
      납입회차		     int default 0,
      최종납입일	     varchar(10) NULL,
      구분			     varchar(50) NULL,
      상세구분		     varchar(50) NULL,
      상태			     varchar(50) NULL,
      차량번호		     varchar(50) NULL,
      보험료		     numeric(18, 0) default 0,
      환산보험료	     numeric(18, 0) default 0,
      OA환산		     numeric(18, 0) default 0,
      초회수수료	     numeric(18, 0) default 0,
      유지수수료	     numeric(18, 0) default 0,
      환수수수료	     numeric(18, 0) default 0,
      OA수수료	         numeric(18, 0) default 0,
      기타수수료	     numeric(18, 0) default 0,
      수수료총액	     numeric(18, 0) default 0,
      지급수수료	     numeric(18, 0) default 0,
      자동차비례수수료   numeric(18,0) default 0,
      자동차성과수수료   numeric(18,0) default 0,
      수금수수료         numeric(18,0) default 0,
      제휴사구분		 varchar(50) NULL,
      보종		         varchar(50) NULL
    ) 


    select @사원코드	= (case when @사원코드	 = ''		then '%' else @사원코드+'%' end)
    select @제휴사	    = (case when @제휴사	 = '00000'	then '%' else @제휴사+'%' end)

    select @본부코드	= (case when @본부코드 IN ('00000','0000000000') then '%' else @본부코드+'%' end)
    select @지사코드	= (case when @지사코드 IN ('00000','0000000000') then '%' else @지사코드+'%' end)
    select @지점코드	= (case when @지점코드 IN ('00000','0000000000') then '%' else @지점코드+'%' end)
    select @센터코드	= (case when @센터코드 IN ('00000','0000000000') then '%' else @센터코드+'%' end)
	select @팀코드	    = (case when @팀코드   IN ('00000','0000000000') then '%' else @팀코드+'%' end)
	
    select @제휴사구분  = (case when @제휴사구분 = ''	then '%' else @제휴사구분+'%' end)

   -- if @구분 = '전체'   select @구분 = ''
    -- MEGA GA : 보험료/환산보험료 각각 계산할 것 (SUM 처리 하지 말것) (※2016.12.15 백성흠 추가)
    -- Pay_증권번호별수수료 테이블  PK 없어짐.

    if @구분 IN ('정상','전체','시책제외')
    begin
       --1. 생보 + 손보[일반/자동차] : 기존 로직처럼 GROUP 처리
       insert #결과
              (수령사원코드, 수령사원명, 모집사원, 사업단명, 본부명, 지점명, 센터명, 팀명, 증권번호, 상품구분, 상품명, 계약일자, 
               제휴사명, 계약자명, 납입방법, 납입회차, 최종납입일, 구분, 상세구분, 상태, 차량번호, 보험료, 환산보험료, OA환산, 
               초회수수료, 유지수수료, 환수수수료, OA수수료, 기타수수료, 수수료총액, 지급수수료, 자동차비례수수료, 자동차성과수수료, 수금수수료,
   		       제휴사구분, 보종)
       select 수령사원코드,
              MAX(수령사원명) AS 수령사원명, 
		      ''          AS 모집사원, 
		      MAX(본부명) AS 본부명, 
		      MAX(지사명) AS 지사명, 
		      MAX(지점명) AS 지점명, 
		      MAX(센터명)   AS 센터명,
			  '' as 팀명,
              증권번호,
		      상품구분,
		      MAX(상품명)   AS 상품명,
		      MAX(계약일자) AS 계약일자,
		      MAX(제휴사명) AS 제휴사명,
		      MAX(계약자명) AS 계약자명,
		      납입방법,
		      납입회차,
		      MAX(최종납입일) AS 최종납입일,
		      구분,
		      상세구분,
              상태,
		      MAX(차량번호) AS 차량번호,
   	   
   	          MAX(isnull(보험료,0))   AS 보험료,
   	          환산보험료      AS 환산보험료, 
   	      
   	          SUM(OA환산)     AS OA환산, 
   	          sum(초회수수료) AS 초회수수료, 
		      sum(유지수수료) AS 유지수수료,
		      sum(환수수수료) AS 환수수수료, 
		      sum(isnull(OA수수료,0))   AS OA수수료, 
		      sum(isnull(기타수수료,0)) AS 기타수수료,
   	          sum(isnull(초회수수료,0)+isnull(유지수수료,0)+ISNULL(환수수수료,0) + ISNULL(기타수수료,0)) AS 수수료총액,
          		  
		      0 AS 지급수수료,

   	          sum(isnull(자동차비례수수료,0)) AS 자동차비례수수료, 
   	          sum(isnull(자동차성과수수료,0)) AS 자동차성과수수료,
   	          sum(isnull(수금수수료,0)) AS 수금수수료,
   	          MAX(제휴사구분) AS 제휴사구분, 
		      MAX(보종) AS 보종
         from Pay_증권번호별수수료v a (NOLOCK)
        where 업적년월 = @마감년월
          and 수령사원코드 like @사원코드
          and 제휴사   like @제휴사 
          and 본부코드 like @본부코드 
          and 지사코드 like @지사코드 
          and 지점코드 like @지점코드 
          and 센터코드 like @센터코드 
		  and 팀코드   like @팀코드
          and 제휴사구분 like @제휴사구분
          and isnull(구분,'') = '정상'
          and isnull(증권번호,'') like @증권번호+'%'
	      and ( (제휴사구분 = '생보') OR (제휴사구분 = '손보' AND 상품구분 <> '장기') )
        group by 수령사원코드,증권번호,상품구분,납입방법,납입회차,구분,상세구분,상태,환산보험료

       --2. 손보[장기] : 원장 그대로 저장
       insert #결과
              (수령사원코드, 수령사원명, 모집사원, 사업단명, 본부명, 지점명, 센터명, 팀명, 증권번호, 상품구분, 상품명, 계약일자, 
               제휴사명, 계약자명, 납입방법, 납입회차, 최종납입일, 구분, 상세구분, 상태, 차량번호, 보험료, 환산보험료, OA환산, 
               초회수수료, 유지수수료, 환수수수료, OA수수료, 기타수수료, 수수료총액, 지급수수료, 자동차비례수수료, 자동차성과수수료, 수금수수료,
   		       제휴사구분, 보종)
       select 수령사원코드,isnull(수령사원명,'') 수령사원명, '' 모집사원,본부명,지사명,지점명,센터명, '' as 팀명,
              증권번호,상품구분,상품명,계약일자,제휴사명,계약자명,납입방법,납입회차,최종납입일,구분,상세구분,
              상태,차량번호,
   	   
   	          보험료,
   	          환산보험료, 
   	      
   	          0 as OA환산, 
   	          초회수수료, 
		      유지수수료, 
		      환수수수료, 
		      ISNULL(OA수수료,0)   AS OA수수료, 
		      ISNULL(기타수수료,0) AS 기타수수료,
   	          ISNULL(초회수수료,0)+ISNULL(유지수수료,0)+ISNULL(환수수수료,0)+ISNULL(기타수수료,0) AS 수수료총액,

		      0 as 지급수수료,

   	          isnull(자동차비례수수료,0) as 자동차비례수수료, 
   	          isnull(자동차성과수수료,0) as 자동차성과수수료,
   	          isnull(수금수수료,0)       as 수금수수료,
   	          제휴사구분, 보종
         from Pay_증권번호별수수료v a (NOLOCK)
        where 업적년월 = @마감년월
          and 수령사원코드 like @사원코드
          and 제휴사   like @제휴사 
          and 본부코드 like @본부코드 
          and 지사코드 like @지사코드 
          and 지점코드 like @지점코드 
          and 센터코드 like @센터코드 
		  and 팀코드   like @팀코드
          and 제휴사구분 like @제휴사구분
          and isnull(구분,'') = '정상'
          and isnull(증권번호,'') like @증권번호+'%'
	      and (제휴사구분 = '손보' AND 상품구분 = '장기' )
    end

    if @구분 in ('전체','예외')
    begin
	/*
       insert #결과
              (수령사원코드, 수령사원명, 모집사원, 사업단명, 본부명, 지점명, 팀명, 증권번호, 상품구분, 상품명, 계약일자, 
               제휴사명, 계약자명, 납입방법, 납입회차, 최종납입일, 구분, 상세구분, 상태, 차량번호, 보험료, 환산보험료, OA환산, 
               초회수수료, 유지수수료, 환수수수료, OA수수료, 기타수수료, 수수료총액, 지급수수료, 자동차비례수수료, 자동차성과수수료, 수금수수료,
   		       제휴사구분, 보종)
       select 수령사원코드,isnull(수령사원명,'') 수령사원명,'' 모집사원,본부명,지사명,지점명,팀명,
              증권번호,상품구분,상품명,계약일자,제휴사명,계약자명,납입방법,납입회차,최종납입일,구분,상세구분,
              상태,차량번호,

		      max(isnull(보험료,0))     as 보험료,
		      max(isnull(환산보험료,0)) as 환산보험료, 
		      0 as OA환산, 

   	          sum(초회수수료) AS 초회수수료, 
		      sum(유지수수료) AS 유지수수료,
		      sum(환수수수료) AS 환수수수료, 
		      sum(isnull(OA수수료,0))   AS OA수수료,
		      sum(isnull(기타수수료,0)) AS 기타수수료, 
   	          sum(isnull(초회수수료,0)+isnull(유지수수료,0)+ISNULL(환수수수료,0)+ISNULL(기타수수료,0)) AS 수수료총액,

              0 AS 지급수수료,

   	          sum(isnull(자동차비례수수료,0)) AS 자동차비례수수료, 
   	          sum(isnull(자동차성과수수료,0)) AS 자동차성과수수료,
   	          sum(isnull(수금수수료,0)) AS 수금수수료,
   	         제휴사구분, 보종
         from Pay_증권번호별수수료v a (NOLOCK)
        where 마감일자 = @마감년월
          and 수령사원코드 like @사원코드 
          and 제휴사   like @제휴사 
          and 본부코드 like @본부코드 
          and 지사코드 like @지사코드 
          and 지점코드 like @지점코드 
          and 센터코드 like @센터코드 
		  and 팀코드   like @팀코드
          and 제휴사구분 like @제휴사구분
          and isnull(구분,'') <> '정상'
          and isnull(증권번호,'') like @증권번호+'%'
          group by 수령사원코드,수령사원명,본부명,지사명,지점명,팀명,
              증권번호,상품구분,상품명,계약일자,제휴사명,계약자명,납입방법,납입회차,최종납입일,구분,상세구분,상태,차량번호,제휴사구분, 보종
	*/

		insert #결과
					  (수령사원코드, 수령사원명,  사업단명, 본부명, 지점명, 센터명, 팀명, 증권번호, 
					   제휴사명,  구분, 상세구분, 상태, 기타수수료, 수수료총액, 지급수수료, 
   					   제휴사구분, 보종)  
		select   수금사원, 수금사원명, 본부명,지사명,지점명,센터명,팀명
			   , isnull(증권번호,'')	AS 증권번호
			   , isnull(a.보험사명,'') AS 보험사명
	   	   
			   , isnull(case when 과표여부 ='Y' then '과표' else '비과표' end,'') as 구분
			   , 지급_공제항목	AS 상세구분
			   , case when 시책여부='Y' then '시책' else '예외처리' end as 상태

			   , sum(isnull(지급액,0)-isnull(공제액,0))	기타수수료
			   , sum(isnull(지급액,0)-isnull(공제액,0))	수수료총액
			   , 0 AS 지급수수료

			   , 보험사구분
			   , '' 보종

		  from Pay_수수료_예외처리2V a(nolock)
		 where 업적년월 = @마감년월
		   and 보험사코드   like @제휴사 
		   and 본부코드 like @본부코드 
		   and 지사코드 like @지사코드 
		   and 지점코드 like @지점코드 
		   and 센터코드 like @센터코드 
		   and 팀코드   like @팀코드
		   and 예외처리구분 = '수입' 
		   and 수금사원 like @사원코드
		   and 보험사구분 like @제휴사구분
		   group by 수금사원,수금사원명,본부명,지사명,지점명,센터명,팀명,
					  증권번호,보험사명,과표여부,지급_공제항목,시책여부,보험사구분

    end   
   
    if @구분 in ('시책제외')
    begin
	/*
       insert #결과
              (수령사원코드, 수령사원명, 모집사원, 사업단명, 본부명, 지점명, 팀명, 증권번호, 상품구분, 상품명, 계약일자, 
               제휴사명, 계약자명, 납입방법, 납입회차, 최종납입일, 구분, 상세구분, 상태, 차량번호, 보험료, 환산보험료, OA환산, 
               초회수수료, 유지수수료, 환수수수료, OA수수료, 기타수수료, 수수료총액, 지급수수료, 자동차비례수수료, 자동차성과수수료, 수금수수료,
   		       제휴사구분, 보종)
       select 수령사원코드,isnull(수령사원명,'') 수령사원명,'' 모집사원,본부명,지사명,지점명,팀명,
              증권번호,상품구분,상품명,계약일자,제휴사명,계약자명,납입방법,납입회차,최종납입일,구분,상세구분,
              상태,차량번호,
		      max(isnull(보험료,0))     as 보험료,
		      max(isnull(환산보험료,0)) as 환산보험료, 
		      0 as OA환산, 

   	          sum(초회수수료) AS 초회수수료, 
		      sum(유지수수료) AS 유지수수료,
		      sum(환수수수료) AS 환수수수료, 
		      sum(isnull(OA수수료,0))   AS OA수수료,
		      sum(isnull(기타수수료,0)) AS 기타수수료, 
   	          sum(isnull(초회수수료,0)+isnull(유지수수료,0)+ISNULL(환수수수료,0)+ISNULL(기타수수료,0)) AS 수수료총액,

              0 AS 지급수수료,
   	      
		      sum(isnull(자동차비례수수료,0)) AS 자동차비례수수료, 
   	          sum(isnull(자동차성과수수료,0)) AS 자동차성과수수료,
   	          sum(isnull(수금수수료,0)) AS 수금수수료,
   	          제휴사구분, 보종
         from Pay_증권번호별수수료v a (NOLOCK)
        where 마감일자 = @마감년월
          and 수령사원코드 like @사원코드 
          and 제휴사   like @제휴사 
          and 본부코드 like @본부코드 
          and 지사코드 like @지사코드 
          and 지점코드 like @지점코드 
          and 센터코드 like @센터코드 
		  and 팀코드   like @팀코드 
          and 제휴사구분 like @제휴사구분
          and isnull(구분,'') not in ('비과표','과표')
          and isnull(상태,'') <> '시책'
          and isnull(증권번호,'') like @증권번호+'%'
          group by 수령사원코드,수령사원명,본부명,지사명,지점명,팀명,
              증권번호,상품구분,상품명,계약일자,제휴사명,계약자명,납입방법,납입회차,최종납입일,구분,상세구분,상태,차량번호,제휴사구분, 보종
	*/

		insert #결과
					  (수령사원코드, 수령사원명,  사업단명, 본부명, 지점명,센터명, 팀명, 증권번호, 
					   제휴사명,  구분, 상세구분, 상태, 기타수수료, 수수료총액, 지급수수료, 
   					   제휴사구분, 보종)  
		select   수금사원, 수금사원명, 본부명,지사명,지점명,센터명,팀명
			   , isnull(증권번호,'')	AS 증권번호
			   , isnull(a.보험사명,'') AS 보험사명
	   	   
			   , isnull(case when 과표여부 ='Y' then '과표' else '비과표' end,'') as 구분
			   , 지급_공제항목	AS 상세구분
			   , case when 시책여부='Y' then '시책' else '예외처리' end as 상태

			   , sum(isnull(지급액,0)-isnull(공제액,0))	기타수수료
			   , sum(isnull(지급액,0)-isnull(공제액,0))	수수료총액
			   , 0 AS 지급수수료

			   , 보험사구분
			   , '' 보종

		  from Pay_수수료_예외처리2V a(nolock)
		 where 업적년월 = @마감년월
		   and 보험사코드   like @제휴사 
		   and 본부코드 like @본부코드 
		   and 지사코드 like @지사코드 
		   and 지점코드 like @지점코드 
		   and 센터코드 like @센터코드 
		   and 팀코드   like @팀코드
		   and 예외처리구분 = '수입'
		   and 시책여부<>'Y' 
		   and 보험사구분 like @제휴사구분
		   group by 수금사원,수금사원명,본부명,지사명,지점명,센터명,팀명,
					  증권번호,보험사명,과표여부,지급_공제항목,시책여부,보험사구분
    end   
   
    update a
	set    구분 = 상태
	from   #결과 as a
	where  제휴사명 = 'KB손보' -- 코드 : ISR201
	and	   ISNULL(상태,'') IN('부활','환수','미유지')


    --결과 조회 (※생보인경우 상품구분은 Default Value = 장기)
    select 수령사원코드, 수령사원명, 모집사원, 사업단명, 본부명, 지점명,센터명, 팀명, 증권번호, 
           (case when 제휴사구분 = '생보' and 상품구분 = '' then '장기' else 상품구분 end) as 상품구분, 
	       상품명, 계약일자, 
           제휴사명, 계약자명, 납입방법, 납입회차, 최종납입일, 구분, 상세구분, 상태, 차량번호, 
	       보험료, 환산보험료, OA환산, 
           초회수수료, 유지수수료, 환수수수료, OA수수료, 기타수수료, 


	       (수수료총액) AS 수수료총액, 
	       (수수료총액 - OA수수료) AS 총액OA제외, 


	       지급수수료, --지급수수료는 여기 로직에서는 구하지 않는다.
	       자동차비례수수료, 자동차성과수수료, 수금수수료, 제휴사구분, 보종
     from #결과 a
     order by 제휴사구분,제휴사명,수령사원코드 desc
 end
END
