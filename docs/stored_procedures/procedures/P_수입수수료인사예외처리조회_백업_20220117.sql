


 -- 신전산 MegaNet 반영 완료

/*
-- exec P_수입수수료인사예외처리조회 '02', 'S', '20150228', '00000','00000','00000','00000', '','',''
-- exec P_수입수수료인사예외처리조회 '01', 'S', '202002', '','','','', '','',''
-- exec P_수입수수료인사예외처리조회 '02', 'S2', '', '','','','', '','','','','','','M830001','',''
*/
CREATE PROCEDURE [dbo].[P_수입수수료인사예외처리조회_백업_20220117]
    @구분		     varchar(3) = '01',      --01:매칭오류계약, 02:기존인사정보, 03:엑셀 일괄등록 결과확인
	@작업구분	     varchar(5) = 'S',       --I/U/D/S/Batch/S2
	@마감일자        varchar(8) = '',        --마감일자
				     
	@조회본부코드    varchar(10) = '',         --본부코드(사업단)
	@조회지사코드    varchar(10) = '',         --지사코드(본부)
	@조회지점코드    varchar(10) = '',         --지점코드
	@조회센터코드    varchar(10) = '',         --센터코드
	@조회사원코드    varchar(10) = '',        --사원코드
	@조회보험사코드  varchar(10) = '',        --보험사코드	
	@조회증권번호    varchar(50) = '',        --증권번호
	@조회정합성여부    varchar(1) = '',       --정합성여부(Y/N)
	@조회작업완료여부  varchar(1) = '',        --작업완료여부(Y/N/D)
	@로그인사원코드		VARCHAR(10) = '', -- 2020.06.15 손혜진 추가
	@변경사원코드      varchar(10) = '',
	@변경시작일자      varchar(8)  = '',
	@변경종료일자      varchar(8)  = ''
AS
set nocount on

BEGIN

DECLARE 
  @업적년월     VARCHAR(6)  = ''
  
create table #임시(
 마감일자      varchar(8),
 제휴사        varchar(50),
 증권번호      varchar(50),
 수금사원      varchar(10), 
 수령사원코드  varchar(10), 
 사원코드      varchar(10), 
 본부코드      varchar(10),
 지사코드      varchar(10),
 지점코드      varchar(10),
 센터코드      varchar(10),
 팀코드        varchar(10)
 )


if @조회본부코드 = '' begin
    select @조회지사코드 = ''
	select @조회지점코드 = ''
	select @조회센터코드 = ''
end
if (@조회본부코드 <> '' and @조회지사코드 = '') begin
	select @조회지점코드 = ''
	select @조회센터코드  = ''
end

SELECT @업적년월 = LEFT(@마감일자,6);

/***********************************************************************************************
                    01 : 매칭오류계약 작업 (시작)
*************************************************************************************************/
if @구분 = '01' begin
   if @작업구분 = 'S' begin
		------------------------------------------------------------------------------------------------------------//START
        --1.Pay_증권번호별수수료 (사원코드 or 수령사원코드 공백자) 조회  (수령사원명 = 수령사원코드에 대한 이름)
        select @업적년월 AS 업적년월, 
		       a.제휴사 as 보험사코드, MAX(a.제휴사명) as 보험사명, 
			   a.증권번호, a.수금사원, a.수령사원코드, a.사원코드, MAX(a.수령사원명) as 사원명,
               a.본부코드, MAX(isnull(a.본부명,'')) AS 본부명, 
			   a.지사코드, MAX(isnull(a.지사명,'')) AS 지사명, 
			   a.지점코드, MAX(isnull(a.지점명,'')) AS 지점명, 
			   a.센터코드, MAX(isnull(a.센터명,'')) AS 센터명,
			   a.팀코드,   MAX(isnull(a.팀명,''))   AS 팀명,
		       a.상품구분, MAX(a.상품명) AS 상품명, MAX(a.계약일자) AS 계약일자, MAX(a.계약자명) AS 계약자명, a.납입방법, 
		       max(isnull(보험료,0)) as 보험료, max(isnull(환산보험료,0)) as 환산보험료,
		       sum(isnull(초회수수료,0)+isnull(유지수수료,0)+ISNULL(환수수수료,0) + ISNULL(기타수수료,0)) as 수수료총액 
          from Pay_증권번호별수수료v a (nolock)
         where a.업적년월 = @업적년월  
		   and isnull(a.수령사원코드,'') like @조회사원코드+'%'   
		   and isnull(a.제휴사,'')       like @조회보험사코드+'%' 
	       and isnull(a.본부코드,'')     like @조회본부코드+'%'
	       and isnull(a.지사코드,'')     like @조회지사코드+'%'
	       and isnull(a.지점코드,'')     like @조회지점코드+'%'
	       and isnull(a.센터코드,'')      like @조회센터코드+'%'  	
		   and isnull(a.증권번호,'')     like @조회증권번호+'%'	
		   and a.본부코드 <> '0000000005' 
		   and a.구분 = '정상'
           and a.상세구분 = '수입수수료'
           and (a.사원코드 = '' or a.수령사원코드 = '')           
         group by a.제휴사, a.증권번호, a.수금사원, a.수령사원코드, a.사원코드,
                  a.본부코드, a.지사코드, a.지점코드, a.센터코드, a.팀코드, a.상품구분, a.납입방법
		------------------------------------------------------------------------------------------------------------//END
        union all
		------------------------------------------------------------------------------------------------------------//START
        --2.Pay_증권번호별수수료 (사원코드가 사업단코드로 등록된 자료) 조회  (사원명 = 수령사원코드에 대한 이름)
        select @업적년월 AS 업적년월, 
		       a.제휴사 as 보험사코드, MAX(a.제휴사명) as 보험사명, 
			   a.증권번호, a.수금사원, a.수령사원코드, a.사원코드, MAX(a.수령사원명) as 사원명,
               a.본부코드, MAX(isnull(a.본부명,'')) AS 본부명, 
			   a.지사코드, MAX(isnull(a.지사명,'')) AS 지사명, 
			   a.지점코드, MAX(isnull(a.지점명,'')) AS 지점명, 
			   a.센터코드, MAX(isnull(a.센터명,'')) AS 센터명,
			   a.팀코드,   MAX(isnull(a.팀명,''))   AS 팀명,
		       a.상품구분, MAX(a.상품명) AS 상품명, MAX(a.계약일자) AS 계약일자, MAX(a.계약자명) AS 계약자명, a.납입방법, 
		       max(isnull(보험료,0)) as 보험료, max(isnull(환산보험료,0)) as 환산보험료,
		       sum(isnull(초회수수료,0)+isnull(유지수수료,0)+ISNULL(환수수수료,0) + ISNULL(기타수수료,0)) as 수수료총액 
          from Pay_증권번호별수수료v a (nolock)
		       inner join 사원마스터 b (nolock) on a.사원코드 = b.사원코드 and b.사원명 like '%사업단%'
         where a.업적년월 = @업적년월 	   
		   and isnull(a.수령사원코드,'') like @조회사원코드+'%'   
		   and isnull(a.제휴사,'')       like @조회보험사코드+'%' 
	       and isnull(a.본부코드,'')     like @조회본부코드+'%' 
	       and isnull(a.지사코드,'')     like @조회지사코드+'%' 
	       and isnull(a.지점코드,'')     like @조회지점코드+'%' 
	       and isnull(a.센터코드,'')     like @조회센터코드+'%'   	
		   and isnull(a.증권번호,'')     like @조회증권번호+'%' 	
		   and a.본부코드 <> '0000000005' 
		   and a.구분 = '정상'
           and a.상세구분 = '수입수수료'
         group by a.제휴사, a.증권번호, a.수금사원, a.수령사원코드, a.사원코드,
                  a.본부코드, a.지사코드, a.지점코드, a.센터코드, a.팀코드, a.상품구분, a.납입방법          
		------------------------------------------------------------------------------------------------------------//END		
        union all
		------------------------------------------------------------------------------------------------------------//START
        --3.Pay_증권번호별수수료 (본부코드:0000000005 -> 메가본사 Default Value은 모든 사업단에서 볼 수 있도록 수정)
        select @업적년월 AS 업적년월, 
		       a.제휴사 as 보험사코드, MAX(a.제휴사명) as 보험사명, 
			   a.증권번호, a.수금사원, a.수령사원코드, a.사원코드, MAX(a.수령사원명) as 사원명,
               a.본부코드, MAX(isnull(a.본부명,'')) AS 본부명, 
			   a.지사코드, MAX(isnull(a.지사명,'')) AS 지사명, 
			   a.지점코드, MAX(isnull(a.지점명,'')) AS 지점명, 
			   a.센터코드, MAX(isnull(a.센터명,'')) AS 센터명,
			   a.팀코드,   MAX(isnull(a.팀명,''))   AS 팀명,
		       a.상품구분, MAX(a.상품명) AS 상품명, MAX(a.계약일자) AS 계약일자, MAX(a.계약자명) AS 계약자명, a.납입방법, 
		       max(isnull(보험료,0)) as 보험료, max(isnull(환산보험료,0)) as 환산보험료,
		       sum(isnull(초회수수료,0)+isnull(유지수수료,0)+ISNULL(환수수수료,0) + ISNULL(기타수수료,0)) as 수수료총액 
          from Pay_증권번호별수수료v a (nolock)
         where a.업적년월 = @업적년월	   
		   and isnull(a.수령사원코드,'') like @조회사원코드+'%'   
		   and isnull(a.제휴사,'')       like @조회보험사코드+'%' 
	       and isnull(a.본부코드,'')  = '0000000005' 
	       and isnull(a.지사코드,'')  = ''
	       and isnull(a.지점코드,'')  = ''
	       and isnull(a.센터코드,'')  = ''
		   and isnull(a.증권번호,'')  like @조회증권번호+'%' 			   
		   and a.구분 = '정상'
           and a.상세구분 = '수입수수료'           
         group by a.제휴사, a.증권번호, a.수금사원, a.수령사원코드, a.사원코드,
                  a.본부코드, a.지사코드, a.지점코드, a.센터코드, a.팀코드, a.상품구분, a.납입방법
         order by a.본부코드, a.지사코드, a.제휴사
		------------------------------------------------------------------------------------------------------------//END
   end
end
/***********************************************************************************************
                    01 : 매칭오류계약 작업 (끝)
*************************************************************************************************/


/***********************************************************************************************
                    02 : 기존 인사정보 작업 (시작)
-- 증번관리_NEW : 마감일자는 사용하지 않는다.
*************************************************************************************************/
if @구분 = '02' begin

   if @작업구분 = 'S' begin

        --1.Pay_증번관리_NEW 조회
		select a.SEQ,
		       a.업적년월, a.보험사코드, LTRIM(RTRIM(B.NM_CODE)) AS 보험사명,
			   a.증권번호, a.사용인코드 as 시점_사용인코드, a.사원코드, ISNULL(G.사원명,'') AS 사원명,
               A.본부코드, ISNULL(C.점포명,'') AS 본부명, 
			   A.지사코드, ISNULL(D.점포명,'') AS 지사명, 
			   A.지점코드, ISNULL(E.점포명,'') AS 지점명, 
			   --'' AS 센터코드, '' AS 센터명,
			   --'' AS 팀코드,   '' AS 팀명, 
			   ISNULL(AA.계약자명,'') AS 계약자, '' AS chk
			   ,AA.초회보험료 as 보험료
			   ,AA.환산P_1차년도 as 환산성적
			   ,AA.수금사용인코드 as 사용인코드
			   ,AA.상품코드 
			   ,AA.상품종류
			   ,AA.상품명 			   
			   ,AA.계약일자
			   ,AA.납입주기
			   --,AA.납기명
			   ,AA.납기코드 as 납입기간
			   , case when isnull(AA.계약이관구분명,'') = '' then '00' else AA.계약이관구분명 end as 계약이관구분명  
			   ,convert(varchar(8),A.시스템일자,112) as 신규일자
			   ,convert(varchar(8),A.수정일자,112) as 변경일자
			   ,H.사업단명 as 변경소속 
			   ,A.수정자   as 변경자코드 
			   ,H.사원명 as 변경자성명
          FROM 증번관리_NEW A (NOLOCK)  -- 수입수수료 집계시...반영됨.
		       left outer join 증번관리_계약마스터V AA(nolock) on A.보험사코드 = AA.보험사코드 
			                   --and A.증권번호 = AA.증권번호  -- 증번관리전용view

							   -- 증번관리_new(증권번호 앞 0 존재), 계약마스터(증권번호 앞 0 제거) : 2022.01.17 백성흠 수정
							   AND A.증권번호
							      = (CASE WHEN (A.보험사코드 in ('ISR104','ISR114')  AND A.증권번호 LIKE '0%') THEN CONVERT(NUMERIC, REPLACE(AA.증권번호,' ','')) ELSE AA.증권번호 END)
		       LEFT OUTER JOIN SY_HRCODE B (NOLOCK)  ON A.보험사코드 = B.CD_CODE AND B.CL_CODE = 'IS01' AND B.CD_CODE <> '*'
			   LEFT OUTER JOIN 점포마스터 C (NOLOCK) ON A.본부코드 = C.점포코드
			   LEFT OUTER JOIN 점포마스터 D (NOLOCK) ON A.지사코드 = D.점포코드
			   LEFT OUTER JOIN 점포마스터 E (NOLOCK) ON A.지점코드 = E.점포코드
			   LEFT OUTER JOIN 사원마스터 G (NOLOCK) ON A.사원코드 = G.사원코드
			   LEFT OUTER JOIN 사원마스터v H (NOLOCK) ON A.수정자 = H.사원코드  
		 where isnull(a.사원코드,'')    like @조회사원코드+'%'   
		   and isnull(a.보험사코드,'')  like @조회보험사코드+'%' 
	       and isnull(a.본부코드,'')    like @조회본부코드+'%' 
	       and isnull(a.지사코드,'')    like @조회지사코드+'%' 
	       and isnull(a.지점코드,'')    like @조회지점코드+'%' 	
		   and isnull(a.증권번호,'')    like @조회증권번호+'%'
		   and A.보험사코드 not in ('ISR104')  -- 흥국생명은 별도로,, 조회(계약마스터 증번과 틀려서)
        -- order by a.본부코드, a.지사코드, a.지점코드, a.보험사코드, a.증권번호
 
		union all

		select a.SEQ,
		       a.업적년월, a.보험사코드, LTRIM(RTRIM(B.NM_CODE)) AS 보험사명,
			   a.증권번호, a.사용인코드 as 시점_사용인코드, a.사원코드, ISNULL(G.사원명,'') AS 사원명,
               A.본부코드, ISNULL(C.점포명,'') AS 본부명, 
			   A.지사코드, ISNULL(D.점포명,'') AS 지사명, 
			   A.지점코드, ISNULL(E.점포명,'') AS 지점명, 
			   --'' AS 센터코드, '' AS 센터명,
			   --'' AS 팀코드,   '' AS 팀명, 
			   ISNULL(AA.계약자명,'') AS 계약자, '' AS chk
			   ,AA.초회보험료 as 보험료
			   ,AA.환산P_1차년도 as 환산성적
			   ,AA.수금사용인코드 as 사용인코드
			   ,AA.상품코드 
			   ,AA.상품종류
			   ,AA.상품명 			   
			   ,AA.계약일자
			   ,AA.납입주기
			   --,AA.납기명
			   ,AA.납기코드 as 납입기간
			   , case when isnull(AA.계약이관구분명,'') = '' then '00' else AA.계약이관구분명 end as 계약이관구분명  
			   ,convert(varchar(8),A.시스템일자,112) as 신규일자
			   ,convert(varchar(8),A.수정일자,112) as 변경일자
			   ,H.사업단명 as 변경소속 
			   ,A.수정자   as 변경자코드 
			   ,H.사원명 as 변경자성명
          FROM 증번관리_NEW A (NOLOCK)  -- 수입수수료 집계시...반영됨.
		       left outer join 증번관리_계약마스터V AA(nolock) on A.보험사코드 = AA.보험사코드 
			                  --and convert(varchar(30),convert(numeric,A.증권번호)) =  AA.증권번호   -- 증번관리전용view

							   -- 증번관리_new(증권번호 앞 0 존재), 계약마스터(증권번호 앞 0 제거) : 2022.01.17 백성흠 수정
							   AND A.증권번호
							      = (CASE WHEN (A.보험사코드 in ('ISR104','ISR114')  AND A.증권번호 LIKE '0%') THEN CONVERT(NUMERIC, REPLACE(AA.증권번호,' ','')) ELSE AA.증권번호 END)
		       LEFT OUTER JOIN SY_HRCODE B (NOLOCK)  ON A.보험사코드 = B.CD_CODE AND B.CL_CODE = 'IS01' AND B.CD_CODE <> '*'
			   LEFT OUTER JOIN 점포마스터 C (NOLOCK) ON A.본부코드 = C.점포코드
			   LEFT OUTER JOIN 점포마스터 D (NOLOCK) ON A.지사코드 = D.점포코드
			   LEFT OUTER JOIN 점포마스터 E (NOLOCK) ON A.지점코드 = E.점포코드
			   LEFT OUTER JOIN 사원마스터 G (NOLOCK) ON A.사원코드 = G.사원코드
			   LEFT OUTER JOIN 사원마스터v H (NOLOCK) ON A.수정자 = H.사원코드  
		 where isnull(a.사원코드,'')    like @조회사원코드+'%'   
		   and isnull(a.보험사코드,'')  like @조회보험사코드+'%' 
	       and isnull(a.본부코드,'')    like @조회본부코드+'%' 
	       and isnull(a.지사코드,'')    like @조회지사코드+'%' 
	       and isnull(a.지점코드,'')    like @조회지점코드+'%' 	
		   and isnull(a.증권번호,'')    like @조회증권번호+'%'
		   and A.보험사코드 in ('ISR104')  -- 흥국생명은 별도로,, 조회(계약마스터 증번과 틀려서)
        order by a.본부코드, a.지사코드, a.지점코드, a.보험사코드, a.증권번호
		 
  end

  -- 변경사원관련 조회시...
  if @작업구분 = 'S2' begin

        --1.Pay_증번관리_NEW 조회
		select a.SEQ,
		       a.업적년월, a.보험사코드, LTRIM(RTRIM(B.NM_CODE)) AS 보험사명,
			   a.증권번호, a.사용인코드 as 시점_사용인코드, a.사원코드, ISNULL(G.사원명,'') AS 사원명,
               A.본부코드, ISNULL(C.점포명,'') AS 본부명, 
			   A.지사코드, ISNULL(D.점포명,'') AS 지사명, 
			   A.지점코드, ISNULL(E.점포명,'') AS 지점명, 
			   --'' AS 센터코드, '' AS 센터명,
			   --'' AS 팀코드,   '' AS 팀명, 
			   ISNULL(AA.계약자명,'') AS 계약자, '' AS chk
			   ,AA.초회보험료 as 보험료
			   ,AA.환산P_1차년도 as 환산성적
			   ,AA.수금사용인코드 as 사용인코드
			   ,AA.상품코드 
			   ,AA.상품종류
			   ,AA.상품명 			   
			   ,AA.계약일자
			   ,AA.납입주기
			   --,AA.납기명
			   ,AA.납기코드 as 납입기간
			   ,AA.계약이관구분명 
			   ,convert(varchar(8),A.시스템일자,112) as 신규일자
			   ,convert(varchar(8),A.수정일자,112) as 변경일자
			   ,H.사업단명 as 변경소속 
			   ,A.수정자   as 변경자코드 
			   ,H.사원명 as 변경자성명
          FROM 증번관리_NEW A (NOLOCK)  -- 수입수수료 집계시...반영됨.
		       left outer join 증번관리_계약마스터V AA(nolock) on A.보험사코드 = AA.보험사코드 and A.증권번호 = AA.증권번호  -- 증번관리전용view
		       LEFT OUTER JOIN SY_HRCODE B (NOLOCK)  ON A.보험사코드 = B.CD_CODE AND B.CL_CODE = 'IS01' AND B.CD_CODE <> '*'
			   LEFT OUTER JOIN 점포마스터 C (NOLOCK) ON A.본부코드 = C.점포코드
			   LEFT OUTER JOIN 점포마스터 D (NOLOCK) ON A.지사코드 = D.점포코드
			   LEFT OUTER JOIN 점포마스터 E (NOLOCK) ON A.지점코드 = E.점포코드
			   LEFT OUTER JOIN 사원마스터 G (NOLOCK) ON A.사원코드 = G.사원코드
			   LEFT OUTER JOIN 사원마스터v H (NOLOCK) ON A.수정자 = H.사원코드  
		 where isnull(A.수정자,'')    like  @변경사원코드+'%'   -- 'M830001%' 
		   and (isnull(A.수정일자,'') <> ''
		        and convert(varchar(8),A.수정일자,112) between  @변경시작일자 and @변경종료일자  -- '20180101' and '20220101' --
		   )
        order by a.본부코드, a.지사코드, a.지점코드, a.보험사코드, a.증권번호
  end
		 

/*
        select a.SEQ,
		       a.업적년월, a.보험사코드, LTRIM(RTRIM(B.NM_CODE)) AS 보험사명,
			   a.증권번호, a.사용인코드, a.사원코드, ISNULL(G.사원명,'') AS 사원명,
               A.본부코드, ISNULL(C.점포명,'') AS 본부명, 
			   A.지사코드, ISNULL(D.점포명,'') AS 지사명, 
			   A.지점코드, ISNULL(E.점포명,'') AS 지점명, 
			   '' AS 센터코드, '' AS 센터명,
			   '' AS 팀코드,   '' AS 팀명, 
			   ISNULL(H.계약자명,'') AS 계약자, '' AS chk
          FROM 증번관리_NEW A (NOLOCK)
		       LEFT OUTER JOIN SY_HRCODE B (NOLOCK)  ON A.보험사코드 = B.CD_CODE AND B.CL_CODE = 'IS01' AND B.CD_CODE <> '*'
			   LEFT OUTER JOIN 점포마스터 C (NOLOCK) ON A.본부코드 = C.점포코드
			   LEFT OUTER JOIN 점포마스터 D (NOLOCK) ON A.지사코드 = D.점포코드
			   LEFT OUTER JOIN 점포마스터 E (NOLOCK) ON A.지점코드 = E.점포코드
			   LEFT OUTER JOIN 사원마스터 G (NOLOCK) ON A.사원코드 = G.사원코드
			   LEFT OUTER JOIN 계약마스터 H (NOLOCK) ON A.증권번호 = H.증권번호 AND A.보험사코드 = H.보험사코드 
         where isnull(a.사원코드,'')    like @조회사원코드+'%'   
		   and isnull(a.보험사코드,'')  like @조회보험사코드+'%' 
	       and isnull(a.본부코드,'')    like @조회본부코드+'%' 
	       and isnull(a.지사코드,'')    like @조회지사코드+'%' 
	       and isnull(a.지점코드,'')    like @조회지점코드+'%' 	
		   and isnull(a.증권번호,'')    like @조회증권번호+'%'
        order by a.본부코드, a.지사코드, a.지점코드, a.보험사코드, a.증권번호
*/ 
end
/***********************************************************************************************
                    02 : 기존 인사정보 작업 (끝)
*************************************************************************************************/

/***********************************************************************************************
                    03 : 엑셀 일괄등록 결과확인 작업 (시작)
*************************************************************************************************/
if @구분 = '03' begin
   if @작업구분 = 'S' begin

        --1.증번관리_예외처리 조회
        select a.일련번호,
		       a.업적년월, a.제휴사코드 AS 보험사코드, LTRIM(RTRIM(B.NM_CODE)) AS 보험사명, 
			   a.증권번호, a.사용인코드, 
			   a.사원코드,  isnull(G.사원명,'') AS 사원명,
               
			   A.본부코드, ISNULL(C.점포명,'') AS 본부명, 
			   A.지사코드, ISNULL(D.점포명,'') AS 지사명, 
			   A.지점코드, ISNULL(E.점포명,'') AS 지점명, 
			   '' AS 센터코드, '' AS 센터명,
			   '' AS 팀코드,   '' AS 팀명, 

			   a.정합성여부,
			   (case when a.정합성여부 <> 'Y' then '사원불량(제외)'
			        else case when a.작업완료여부 = 'Y' then '완료'
			             else case when a.작업완료여부 = 'N' then '미실행' else '중복(제외)' end end end) 작업완료여부,
               a.등록자, h.사원명 as 등록자명, a.작업자, isnull(j.사원명,'') as 작업자명, 
			   convert(varchar(16),a.작업일자,120) as 작업일자, 
			   convert(varchar(16),a.시스템일자,120) as 등록일자
          FROM 증번관리_예외처리 A (NOLOCK)		     
			  LEFT OUTER JOIN SY_HRCODE B (NOLOCK) ON A.제휴사코드 = B.CD_CODE AND B.CL_CODE = 'IS01' AND B.CD_CODE <> '*'
			
			   LEFT OUTER JOIN 점포마스터 C (NOLOCK) ON A.본부코드 = C.점포코드
			   LEFT OUTER JOIN 점포마스터 D (NOLOCK) ON A.지사코드 = D.점포코드
			   LEFT OUTER JOIN 점포마스터 E (NOLOCK) ON A.지점코드 = E.점포코드
			   			 
			   LEFT OUTER JOIN 사원마스터 G (NOLOCK) ON A.사원코드 = G.사원코드

			   LEFT OUTER JOIN 사원마스터 H (NOLOCK) ON A.등록자 = H.사원코드
			   LEFT OUTER JOIN 사원마스터 J (NOLOCK) ON A.작업자 = J.사원코드
         WHERE A.업적년월 = @업적년월
		   and A.등록자 = @로그인사원코드 -- 조직 데이터 없으므로, 작업자 기준으로 조회(구전산에서는 해당 결과내역 안보여줬었음)
		   and isnull(a.사원코드,'')     like ISNULL(@조회사원코드,'')+'%'   
		   and isnull(a.제휴사코드,'')   like ISNULL(@조회보험사코드,'')+'%' 
		   and isnull(a.정합성여부,'')   like (case when @조회정합성여부 = 'A' then '%' else ISNULL(@조회정합성여부,'')+'%' end)		   
		   and isnull(a.작업완료여부,'') like (case when @조회작업완료여부 = 'A' then '%' else ISNULL(@조회작업완료여부,'')+'%' end)
        order by a.일련번호, a.작업완료여부, a.본부코드, a.지사코드, a.지점코드, a.제휴사코드, a.증권번호
   end
end
/***********************************************************************************************
                    03 : 엑셀 일괄등록 결과확인 작업 (끝)
*************************************************************************************************/
END

