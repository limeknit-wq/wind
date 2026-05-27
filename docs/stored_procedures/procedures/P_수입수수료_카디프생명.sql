


-- P_수입수수료_카디프생명 '202306','ADMIN'
CREATE procedure [dbo].[P_수입수수료_카디프생명]
	 @업적년월 varchar(10) = ''
	,@등록자   varchar(10) = ''
as
begin

create table #결과 (
	증권번호		  varchar(50) null,
	모집자코드		  varchar(50) null,
	수금자코드		  varchar(50) null,
	상태			  varchar(50) default '',
	계약일자		  varchar(10) null,
	납입회차		  int null,
	계약자명		  varchar(50) null,
	초회구분		  varchar(10) null,
	납입방법		  varchar(20) null,
	보험료			  numeric(18,0) default 0,
	환산보험료		  numeric(18,0) default 0,
	최종납입일		  varchar(10) null,
	상품명			  varchar(200) null,
	보종              varchar(50) default '',  --구분1(종신,CI,정기,전략) / 구분2(연금,VUL적립,교육,단체,기타보장) / 구분3(저축)
	월초구분		  varchar(5) null,
					  
	모집수수료		  numeric(18,0) default 0,
	보너스수수료	  numeric(18,0) default 0,
	회차			  int,

    -- 2023-07-20 추가
    지급계     		  numeric(18,0) default 0,
    환수계		      numeric(18,0) default 0,

	원장테이블명	  varchar(100) null
)

create table #기준정보 (
	증권번호		varchar(50) null,
    계약일자		varchar(10) null,
	환산보험료		numeric(18,0) default 0
)
create nonclustered index bb_idx on #기준정보(증권번호)

-- 2023-05업적까지 사용
if @업적년월 <= '202305'
begin
    insert #결과
          (증권번호, 모집자코드, 수금자코드, 모집수수료, 보너스수수료, 
           계약일자, 납입회차, 납입방법, 보험료, 환산보험료, 최종납입일, 상품명, 상태, 회차, 월초구분, 계약자명, 초회구분,
	       보종, 원장테이블명)
    select 증권번호, 모집자코드, 모집자코드, 모집수수료, 보너스수수료,       
           left(replace(계약일자,'-',''),8), 회차, 납입방법, 
	       납입보험료, 
	       0 AS 환산보험료, 
	       '' AS 납입월도, 
	       '' AS 보험종류명, 
	       상태, 
	       회차,
	       '', 
	       '',
	       (case when 계약일자 like left(@업적년월,6)+'%' then '초회' else '유지' end) AS 초회구분,
	       상품보종 AS 보종,
	      'RAW2_카디프생명_성과' AS 원장테이블명
      from RAW2_카디프생명_성과 (NOLOCK)
     where 업적년월 = @업적년월 
       and isnull(증권번호,'') <> ''
end --  End of if

-- 변경원장적용, 2023-07-20
insert #결과
        (증권번호, 모집자코드, 수금자코드, 
        계약일자, 납입회차, 납입방법, 보험료, 환산보험료, 최종납입일, 상품명, 상태, 회차, 월초구분, 계약자명, 초회구분,
	    보종, 지급계, 원장테이블명)
select 증권번호, 모집인코드, 수금인코드,        
        left(replace(계약일,'-',''),8), 최종납입회차, 납입주기, 
	    특약별보험료 as 보험료, 
	    0 AS 환산보험료, 
	    left(left(replace(납입일자,'-',''),8),6) AS 납입월도, 
	    '' AS 보험종류명, 
	    '유지' as 상태, 
	    최종납입회차 as 회차,
	    '', 
	    '',
	    (case when 계약일 like left(@업적년월,6)+'%' then '초회' else '유지' end) AS 초회구분,
	    isnull(보종,'') AS 보종,
         isnull(지급계,0) as 지급계,
	    'RAW2_카디프생명_지급' AS 원장테이블명
    from RAW2_카디프생명_지급 (NOLOCK)
    where 업적년월 = @업적년월 
    and isnull(증권번호,'') <> ''

-- 환수원장 추가, 2023-07-20
insert #결과
        (증권번호, 모집자코드, 수금자코드, 
        계약일자, 납입회차, 납입방법, 보험료, 환산보험료, 최종납입일, 상품명, 상태, 회차, 월초구분, 계약자명, 초회구분,
	    보종, 환수계, 원장테이블명)
select 증권번호, 모집인코드, 수금인코드,        
        left(replace(계약일,'-',''),8), 최종납입회차, 납입주기, 
	    특약별보험료 as 보험료, 
	    0 AS 환산보험료, 
	    left(left(replace(납입일자,'-',''),8),6) AS 납입월도, 
	    '' AS 보험종류명, 
	    isnull(계약상태,'') as 상태, 
	    최종납입회차 as 회차,
	    '', 
	    '',
	    (case when 계약일 like left(@업적년월,6)+'%' then '초회' else '유지' end) AS 초회구분,
	    isnull(보종,'') AS 보종,
         (abs(isnull(계약환수수수료,0))*-1) as 환수계,
	    'RAW2_카디프생명_환수' AS 원장테이블명
    from RAW2_카디프생명_환수 (NOLOCK)
    where 업적년월 = @업적년월 
    and isnull(증권번호,'') <> ''

/*
--해당 로직 사용하지 않음(※2017.12.21 백성흠)
--------------------------------------------------------------------------------------------
delete 증권번호별월초 where 업적년월 = @업적년월 and 제휴사명 = '교보생명'

insert 증권번호별월초
       (업적년월, 제휴사명, 증권번호, 보험료, 월초구분, 비고)
select @업적년월, '교보생명', replace(증권번호,'-',''), 보험료, 월초구분, ''
  from #결과
 where 월초구분 in ('+','-')
--------------------------------------------------------------------------------------------
*/



update #결과 set 계약일자 = left(replace(replace(replace(replace(계약일자,'/',''),'-',''),'.',''),' ',''),8);

 --매칭 --------------------------------------------------------------------------------------------------------------------------------
update #결과 set 계약일자		= isnull((select top 1 계약일자		from #결과 a where a.증권번호 = #결과.증권번호 and isnull(계약일자,'')  <> ''),'')
update #결과 set 납입방법		= isnull((select top 1 납입방법		from #결과 a where a.증권번호 = #결과.증권번호 and isnull(납입방법,'')  <> ''),'')   
update #결과 set 보험료			= isnull((select top 1 보험료		from #결과 a where a.증권번호 = #결과.증권번호 and isnull(보험료,0)     <> 0 ),0 )   
update #결과 set 최종납입일		= isnull((select top 1 최종납입일	from #결과 a where a.증권번호 = #결과.증권번호 and isnull(최종납입일,'')<> ''),'')
update #결과 set 상품명			= isnull((select top 1 상품명		from #결과 a where a.증권번호 = #결과.증권번호 and isnull(상품명,  '')  <> ''),'')   
update #결과 set 계약자명		= isnull((select top 1 계약자명		from #결과 a where a.증권번호 = #결과.증권번호 and isnull(계약자명,'')  <> ''),'')
update #결과 set 월초구분		= isnull((select top 1 월초구분		from #결과 a where a.증권번호 = #결과.증권번호 and isnull(월초구분,'')  <> ''),'')   


--1.모집사원 공백시 반영 : (※2020.08.12 백성흠 추가)
UPDATE #결과 
   SET 모집자코드 = ISNULL((SELECT TOP 1 모집자코드	FROM #결과 A WHERE A.증권번호 = #결과.증권번호 AND ISNULL(모집자코드,'')  <> ''),'') 
  WHERE ISNULL(모집자코드,'') = ''

--2.수금자코드 공백시 반영 : (※2020.08.12 백성흠 추가)
UPDATE #결과 
   SET 수금자코드 = ISNULL((SELECT TOP 1 수금자코드	FROM #결과 A WHERE A.증권번호 = #결과.증권번호 AND ISNULL(수금자코드,'')  <> ''),'') 
  WHERE ISNULL(수금자코드,'') = ''
--------------------------------------------------------------------------------------------------------------------------------

/***************************************************************
               환산보험료 세팅 (시작)
 ***************************************************************/
 /*
update a  set a.환산보험료 = (b.환산월초1차 + b.환산월초2차)
  from #결과 a, RAW2_교보생명_대리점건별 b
 where a.증권번호 = b.가입증서번호
   and b.업적년월 = @업적년월  
*/
/***************************************************************
               환산보험료 세팅 (끝)
 ***************************************************************/


-- 모집자코드/수금자코드 앞 0 제거 ---------------------------------------------------------------------------
/*
while 1=1 
begin
	  update #결과 set 모집자코드 = substring(모집자코드,2,50) where 모집자코드 like '0%'
	  if @@ROWCOUNT = 0 break
end

while 1=1 
begin
	  update #결과 set 수금자코드 = substring(수금자코드,2,50) where 수금자코드 like '0%'
	  if @@ROWCOUNT = 0 break
end
*/
---------------------------------------------------------------------------------------------------

 
--상품명/계약일자 계약마스터 값으로 설정 --------------------------//시작
--1.상품명/계약일자 설정
/*
UPDATE A
   SET 상품명   = RTRIM(LTRIM(B.상품명)),
       계약일자 = (CASE WHEN A.계약일자 = '' THEN RTRIM(LTRIM(B.계약일자)) ELSE A.계약일자 END)
  FROM #결과 A
       INNER JOIN 계약마스터 B (NOLOCK) ON A.증권번호 = B.증권번호 AND B.보험사코드 = 'ISR124'   --00041	카디프생명
 WHERE ISNULL(A.상품명,'') = ''
 ;
*/


--2.계약일자 설정
UPDATE A
   SET 계약일자 = RTRIM(LTRIM(B.계약일자))
  FROM #결과 A
       INNER JOIN 계약마스터 B (NOLOCK) ON A.증권번호 = B.증권번호 AND B.보험사코드 = 'ISR124'   --00041	카디프생명
 ;

  -- 보종열 공란일 경우
  /*
 UPDATE	A
 SET	보종 = B.보종
 FROM	#결과 A
 INNER JOIN 
		Pay_증권번호별수수료 B
 ON		A.증권번호 = B.증권번호
 WHERE	ISNULL(A.보종,'') = ''
 AND	B.제휴사 = 'ISR124'
 AND	B.업적년월 = (SELECT MAX(업적년월) FROM Pay_증권번호별수수료 WHERE 증권번호 = A.증권번호 AND 보종 <> '' AND 보종 IS NOT NULL)
 ;
 */

-- 보종열 공란일 경우 로직수정 2023-07-20 ----------------------
SELECT  MAX(B.업적년월) AS 업적년월
        ,MAX(B.제휴사) AS 제휴사
        ,B.증권번호
INTO    #TMP_과거보종기준
FROM    #결과 AS A
INNER JOIN
        PAY_증권번호별수수료 AS B (NOLOCK)
ON      A.증권번호 = B.증권번호
AND     B.제휴사 = 'ISR124'
AND     ISNULL(B.보종,'') <> ''
WHERE   ISNULL(A.보종,'') = ''
GROUP BY B.증권번호

UPDATE	A
 SET	A.보종 = C.보종
 FROM	#결과 AS A
 INNER JOIN 
		#TMP_과거보종기준 AS B
 ON		A.증권번호 = B.증권번호
 INNER JOIN
		Pay_증권번호별수수료 AS C (NOLOCK)
 ON		B.업적년월 = C.업적년월
 AND    B.제휴사 = C.제휴사
 AND    B.증권번호 = C.증권번호
 WHERE	ISNULL(A.보종,'') = ''
;

DROP TABLE #TMP_과거보종기준

--상품명/계약일자 계약마스터 값으로 설정 --------------------------//끝


--※ 지급용_운영커미션 : 수입수수료는 제외(지급에서만 사용됨)
-- 결과 저장 ------------------------------------------------------------------------------------------------------------//시작
--1.삭제
delete from Pay_카디프생명 where 업적년월 = @업적년월;

--2.저장
insert Pay_카디프생명
      (업적년월 ,증권번호, 계약코드,  모집사원, 수금사원, 계약일자, 납입회차, 납입방법, 보험료, 환산보험료, 최종납입일, 상품명, 보종, 상태, 계약자명,
	   모집수수료, 보너스수수료, 지급계, 환수계, 합계, 
	   원장테이블명,
	   등록자, 시스템일자)
select @업적년월, 
       증권번호, '', 
	   모집자코드, 
	   수금자코드, 
       MAX(계약일자) AS 계약일자, 
	   납입회차, 
	   납입방법, 
	   
	   MAX(보험료)   AS 보험료, 
	   환산보험료,
	   MAX(최종납입일)      AS 최종납입일, 
	   MAX(상품명)          AS 상품명, 
	   보종,
	   상태, 
	   MAX(계약자명) AS 계약자명, 
	    
	   SUM(ISNULL(모집수수료,0))        AS 모집수수료,
	   SUM(ISNULL(보너스수수료,0))	  AS 보너스수수료,

       SUM(ISNULL(지급계,0))	  AS 지급계,
       SUM(ISNULL(환수계,0))	  AS 환수계,
	  
	   --합계
       SUM(isnull(모집수수료,0))+SUM(isnull(보너스수수료,0))+SUM(isnull(지급계,0))+SUM(isnull(환수계,0)),
	     
	   MAX(원장테이블명),
	   @등록자,
	   GETDATE()
 from #결과  
 group by 증권번호, 모집자코드, 수금자코드, 납입회차, 납입방법, 환산보험료, 보종, 상태
-- 결과 저장 ------------------------------------------------------------------------------------------------------------//끝




end
