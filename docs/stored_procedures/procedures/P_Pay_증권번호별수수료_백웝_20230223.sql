
 -- 신전산 MegaNet 반영 완료

-- P_Pay_증권번호별수수료 '20150730','','00000','0000001','00000','00000','','전체','','생보'
CREATE proc [dbo].[P_Pay_증권번호별수수료_백웝_20230223]
  @마감년월	  varchar(8)  ='',
  @사원코드	  varchar(15) ='',
  @제휴사	  varchar(15) ='',
  @사업단코드	  varchar(15) ='',
  @본부코드	  varchar(15) ='',
  @지점코드	  varchar(15) ='',
  @센터코드	  varchar(15) ='',
  @팀코드	  varchar(15) ='',
  @구분		  varchar(10) ='',  
  @증권번호   varchar(30) ='',
  @제휴사구분 varchar(10) =''    --''/L/N

as 
SET NOCOUNT ON;

if (@마감년월 < '20190131') begin
  
  exec P_Pay_증권번호별수수료_2018  @마감년월,  @사원코드, @제휴사, @사업단코드, @본부코드,  @지점코드, @센터코드, @구분, @증권번호, @제휴사구분 

end
else begin

CREATE TABLE #결과(
  수령사원코드	     varchar(20) NULL,
  수령사원명	     varchar(50) NULL,
  모집사원		     varchar(20)  NULL,
  사업단명		     varchar(100) NULL,
  본부명		     varchar(100) NULL,
  지점명		     varchar(100) NULL,
  센터명			     varchar(100) NULL,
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
  회사환산		     int default 0,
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


select @사원코드	= (case when isnull(@사원코드,'')	= ''		then '%' else @사원코드+'%' end)
select @제휴사	    = (case when isnull(@제휴사,'')		in ('','00000')	then '%' else @제휴사+'%' end)
select @사업단코드	= (case when isnull(@사업단코드,'')	in ('','00000')	then '%' else @사업단코드+'%' end)
select @본부코드	= (case when isnull(@본부코드,'')	in ('','00000')	then '%' else @본부코드+'%' end)
select @지점코드	= (case when isnull(@지점코드,'')	in ('','00000')	then '%' else @지점코드+'%' end)
select @센터코드	= (case when isnull(@센터코드,'')	in ('','00000')	then '%' else @센터코드+'%' end)
select @팀코드 	    = (case when isnull(@팀코드,'')		in ('','00000')	then '%' else @팀코드+'%' end)

set @제휴사구분 = case when @제휴사구분 = 'L' then '생보'
					   when @제휴사구분 = 'N' then '손보'
					   else ''
				  end

if @구분 = '전체'   select @구분 = ''


-- MEGA GA : 보험료/환산보험료 각각 계산할 것 (SUM 처리 하지 말것) (※2016.12.15 백성흠 추가)
-- Pay_증권번호별수수료 테이블  PK 없어짐.

if @구분 IN ('정상','')
begin
   --1. 생보 + 손보[일반/자동차] : 기존 로직처럼 GROUP 처리
   insert #결과
          (수령사원코드, 수령사원명, 모집사원, 사업단명, 본부명, 지점명,센터명, 팀명, 증권번호, 상품구분, 상품명, 계약일자, 
           제휴사명, 계약자명, 납입방법, 납입회차, 최종납입일, 구분, 상세구분, 상태, 차량번호, 보험료, 환산보험료, 회사환산, 
           초회수수료, 유지수수료, 환수수수료, OA수수료, 기타수수료, 수수료총액, 지급수수료, 자동차비례수수료, 자동차성과수수료, 수금수수료,
   		   제휴사구분, 보종)
   select 수령사원코드,isnull(수령사원명,'') 수령사원명, '' 모집사원,본부명,지사명,지점명,센터명,팀명,
          증권번호,상품구분,상품명,계약일자,제휴사명,계약자명,납입방법,납입회차,최종납입일,구분,상세구분,
          상태,차량번호,
   	   
   	      max(isnull(보험료,0))     AS 보험료,
   	      max(isnull(환산보험료,0)) AS 환산보험료, 
   	      
   	      0 as 회사환산, 
   	      sum(초회수수료) AS 초회수수료, 
		  sum(유지수수료) AS 유지수수료,
		  sum(환수수수료) AS 환수수수료, 
		  sum(isnull(OA수수료,0))   AS OA수수료, 
		  sum(isnull(기타수수료,0)) AS 기타수수료,
   	      sum(isnull(초회수수료,0)+isnull(유지수수료,0)+ISNULL(환수수수료,0) + ISNULL(기타수수료,0)) AS 수수료총액,
          		  
		  0 as 지급수수료,

   	      sum(isnull(자동차비례수수료,0)) as 자동차비례수수료, 
   	      sum(isnull(자동차성과수수료,0)) as 자동차성과수수료,
   	      sum(isnull(수금수수료,0)) as 수금수수료,
   	      제휴사구분, 보종
     FROM Pay_증권번호별수수료V  A
    WHERE 업적년월 = LEFT(@마감년월,6)
      and 수령사원코드 like @사원코드
      and 제휴사   like @제휴사 
      and 본부코드 like @사업단코드 
      and 지사코드 like @본부코드 
      and 지점코드 like @지점코드 
      and 센터코드  like @센터코드
	  and 팀코드   like @팀코드
      and 제휴사구분 like @제휴사구분+'%'
      and isnull(구분,'') like @구분+'%'
      and isnull(증권번호,'') like @증권번호+'%'
	  and ( (제휴사구분 = '생보') OR (제휴사구분 = '손보' AND 상품구분 <> '장기') )
    group by 수령사원코드,수령사원명,본부명,지사명,지점명,센터명,팀명,
          증권번호,상품구분,상품명,계약일자,제휴사명,계약자명,납입방법,납입회차,최종납입일,구분,상세구분,상태,차량번호,환산보험료,제휴사구분, 보종

   --2. 손보[장기] : 원장 그대로 저장
   insert #결과
          (수령사원코드, 수령사원명, 모집사원, 사업단명, 본부명, 지점명,센터명, 팀명, 증권번호, 상품구분, 상품명, 계약일자, 
           제휴사명, 계약자명, 납입방법, 납입회차, 최종납입일, 구분, 상세구분, 상태, 차량번호, 보험료, 환산보험료, 회사환산, 
           초회수수료, 유지수수료, 환수수수료, OA수수료, 기타수수료, 수수료총액, 지급수수료, 자동차비례수수료, 자동차성과수수료, 수금수수료,
   		   제휴사구분, 보종)
   select 수령사원코드,isnull(수령사원명,'') 수령사원명, '' 모집사원,본부명,지사명,지점명,센터명,팀명,
          증권번호,상품구분,상품명,계약일자,제휴사명,계약자명,납입방법,납입회차,최종납입일,구분,상세구분,
          상태,차량번호,
   	   
   	      보험료,
   	      환산보험료, 
   	      
   	      0 as 회사환산, 
   	      초회수수료, 
		  유지수수료, 
		  환수수수료, 
		  isnull(OA수수료,0)   AS OA수수료, 
		  isnull(기타수수료,0) AS 기타수수료,
   	      isnull(초회수수료,0)+isnull(유지수수료,0)+ISNULL(환수수수료,0) + ISNULL(기타수수료,0) AS 수수료총액,

		  0 as 지급수수료,

   	      isnull(자동차비례수수료,0) as 자동차비례수수료, 
   	      isnull(자동차성과수수료,0) as 자동차성과수수료,
   	      isnull(수금수수료,0)       as 수금수수료,
   	      제휴사구분, 보종
     from Pay_증권번호별수수료V  A
    WHERE 업적년월 = LEFT(@마감년월,6)
      and 수령사원코드 like @사원코드
      and 제휴사   like @제휴사 
      and 본부코드 like @사업단코드 
      and 지사코드 like @본부코드 
      and 지점코드 like @지점코드 
      and 센터코드  like @센터코드
	  and 팀코드   like @팀코드
      and 제휴사구분 like @제휴사구분+'%'
      and isnull(구분,'') like @구분+'%'
      and isnull(증권번호,'') like @증권번호+'%'
	  and (제휴사구분 = '손보' AND 상품구분 = '장기' )
end

if @구분 in ('예외')
begin
   insert #결과
          (수령사원코드, 수령사원명, 모집사원, 사업단명, 본부명, 지점명,센터명, 팀명, 증권번호, 상품구분, 상품명, 계약일자, 
           제휴사명, 계약자명, 납입방법, 납입회차, 최종납입일, 구분, 상세구분, 상태, 차량번호, 보험료, 환산보험료, 회사환산, 
           초회수수료, 유지수수료, 환수수수료, OA수수료, 기타수수료, 수수료총액, 지급수수료, 자동차비례수수료, 자동차성과수수료, 수금수수료,
   		   제휴사구분, 보종)
   select 수령사원코드,isnull(수령사원명,'') 수령사원명,'' 모집사원,본부명,지사명,지점명,센터명,팀명,
          증권번호,상품구분,상품명,계약일자,제휴사명,계약자명,납입방법,납입회차,최종납입일,구분,상세구분,
          상태,차량번호,

		  max(isnull(보험료,0))     as 보험료,
		  max(isnull(환산보험료,0)) as 환산보험료, 
		  0 as 회사환산, 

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
   	     제휴사구분, 보종
     from Pay_증권번호별수수료V  A
    WHERE 업적년월 = LEFT(@마감년월,6)
      and 수령사원코드 like @사원코드 
      and 제휴사   like @제휴사 
      and 본부코드 like @사업단코드 
      and 지사코드 like @본부코드 
      and 지점코드 like @지점코드 
      and 센터코드  like @센터코드
	  and 팀코드   like @팀코드
      and 제휴사구분 like @제휴사구분+'%'
      and isnull(구분,'') <> '정상'
      and isnull(증권번호,'') like @증권번호+'%'
      group by 수령사원코드,수령사원명,본부명,지사명,지점명,센터명,팀명,
          증권번호,상품구분,상품명,계약일자,제휴사명,계약자명,납입방법,납입회차,최종납입일,구분,상세구분,상태,차량번호,제휴사구분, 보종
end   
   
if @구분 in ('시책제외')
begin
   insert #결과
          (수령사원코드, 수령사원명, 모집사원, 사업단명, 본부명, 지점명,센터명, 팀명, 증권번호, 상품구분, 상품명, 계약일자, 
           제휴사명, 계약자명, 납입방법, 납입회차, 최종납입일, 구분, 상세구분, 상태, 차량번호, 보험료, 환산보험료, 회사환산, 
           초회수수료, 유지수수료, 환수수수료, OA수수료, 기타수수료, 수수료총액, 지급수수료, 자동차비례수수료, 자동차성과수수료, 수금수수료,
   		   제휴사구분, 보종)
   select 수령사원코드,isnull(수령사원명,'') 수령사원명,'' 모집사원,본부명,지사명,지점명,센터명,팀명,
          증권번호,상품구분,상품명,계약일자,제휴사명,계약자명,납입방법,납입회차,최종납입일,구분,상세구분,
          상태,차량번호,
		  max(isnull(보험료,0))     as 보험료,
		  max(isnull(환산보험료,0)) as 환산보험료, 
		  0 as 회사환산, 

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
   	      제휴사구분, 보종
     from Pay_증권번호별수수료V  A
    WHERE 업적년월 = LEFT(@마감년월,6)
      and 수령사원코드 like @사원코드 
      and 제휴사   like @제휴사 
      and 본부코드 like @사업단코드 
      and 지사코드 like @본부코드 
      and 지점코드 like @지점코드 
      and 센터코드  like @센터코드
	  and 팀코드   like @팀코드
      and 제휴사구분 like @제휴사구분+'%'
      and isnull(구분,'') not in ('비과표')
      and isnull(상태,'') <> '시책'
      and isnull(증권번호,'') like @증권번호+'%'
      group by 수령사원코드,수령사원명,본부명,지사명,지점명,센터명,팀명,
          증권번호,상품구분,상품명,계약일자,제휴사명,계약자명,납입방법,납입회차,최종납입일,구분,상세구분,상태,차량번호,제휴사구분, 보종
end   
   

--결과 조회 (※생보인경우 상품구분은 Default Value = 장기)
select 수령사원코드, 수령사원명, 모집사원, 사업단명, 본부명, 지점명,센터명, 팀명, 증권번호, 
       (case when 제휴사구분 = '생보' and 상품구분 = '' then '장기' else 상품구분 end) as 상품구분, 
	   상품명, 계약일자, 
       제휴사명, 계약자명, 납입방법, 납입회차, 최종납입일, 구분, 상세구분, 상태, 차량번호, 보험료, 환산보험료, 회사환산, 
       초회수수료, 유지수수료, 환수수수료, OA수수료, 기타수수료, 수수료총액, 지급수수료, 자동차비례수수료, 자동차성과수수료, 수금수수료, 제휴사구분, 보종
 from #결과 a
 order by 제휴사구분,제휴사명,수령사원코드 desc

 end