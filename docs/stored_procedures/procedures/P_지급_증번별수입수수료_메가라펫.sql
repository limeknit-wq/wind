
 -- 신전산 MegaNet 반영 완료

-- =============================================
-- Author: 김종진
-- Create date: 2016.07.29
-- Description:	메가라펫-지급수수료 계산용 
--              수입수수료 데이터 조회.

-- exec P_지급_증번별수입수수료_메가라펫 '20160601'
-- =============================================
CREATE PROCEDURE [dbo].[P_지급_증번별수입수수료_메가라펫]
(
	@마감일자	varchar(10)
)
AS
BEGIN
	SET NOCOUNT ON;

	declare 
		@n마감일자 varchar(8);

	select @n마감일자 = convert(varchar(8), dateadd(dd,-1,dateadd(mm,1,left(@마감일자,6)+'01')),112);

	if exists(select 'X' from 지급_사업단계약업로드 (NOLOCK) where 본부코드 = '0000000002' and 업적년월 = LEFT(@n마감일자,6))
	begin
		--파라미터 : 마감일자, 검색구분,본부코드,보험사코드
		exec P_수수료사업단계약엑셀업로드_조회 @마감일자, '전체', '0000000002', 'ISR107';  --ISR107	한화생명

		return;
	end;

	-- 기초데이터 ---------------------------------------------------------------------------------------------

	select 수령사원코드,본부명,지사명,지점명,팀명,
	       증권번호,상품구분,상품명,계약일자,제휴사,계약자명,납입방법,납입회차
		   ,최종납입일,구분,상세구분,상태,차량번호,0 as 경과회차
		   ,max(isnull(보험료,0)) as 보험료
		   ,max(isnull(환산보험료,0)) as 환산보험료
		   ,0 as 회사환산
		   ,sum(초회수수료) 초회수수료
		   ,sum(유지수수료) 유지수수료
		   ,sum(환수수수료) 환수수수료
		   ,sum(isnull(기타수수료,0)) 기타수수료
	       ,sum(isnull(초회수수료,0)+isnull(유지수수료,0)+ISNULL(환수수수료,0) + ISNULL(기타수수료,0)) as 수수료총액
	       ,sum(isnull(자동차비례수수료,0)) as 자동차비례
	       ,sum(isnull(자동차성과수수료,0)) as 자동차성과
	       ,제휴사구분
	into	#수수료
	from	Pay_증권번호별수수료V  as a (NOLOCK)
	where	업적년월 = LEFT(@n마감일자,6)
	and		본부코드 = '0000000002' -- 메가라펫
	and		지사코드 in('0000000060','0000000067')              -- 라펫본부             하나본부
	and		지점코드 in('0000000085','0000001633','0000000094') -- 라펫,라펫다사랑      라펫하나 
	and		팀코드 not in('0000000445','0000000524')
	and		계약일자 >= '20150701'
	group by 수령사원코드,본부명,지사명,지점명,팀명,증권번호,상품구분,상품명,계약일자,제휴사,계약자명,납입방법
			,납입회차,최종납입일,구분,상세구분,상태,차량번호,제휴사구분


	-- 데이터 정리 작업 ---------------------------------------------------------------------------------------
	update	a
	set		최종납입일  = replace(replace(최종납입일,'-',''),'/','')
			,상품구분	= case when 상품구분 in('일반','자동차') then 상품구분 else '장기' end
	from	#수수료 as a

	update	a
	set		납입회차  = case when left(a.계약일자,1) in('1','2')
							 then (case when left(a.계약일자,6) = left(@n마감일자,6) then 1 else 0 end)
							 else 0
						end
	from	#수수료 as a
	where	isnull(a.계약일자,'') <> ''

	update	a
	set		계약일자  = case when left(a.계약일자,1) in('1','2')
							 then (case when len(a.계약일자) = 6 then a.계약일자+'01' else a.계약일자 end)
							 else 1
					    end
			,경과회차 = case when left(a.계약일자,1) in('1','2')
							 then (case when len(a.계약일자) = 6 then datediff(mm ,a.계약일자+'01' ,convert(varchar(10),getdate(),112))
							            when len(a.계약일자) = 8 then datediff(mm ,a.계약일자 ,convert(varchar(10),getdate(),112))
									    else 1
							       end)
							 else 1
					    end
	from	#수수료 as a
	where	isnull(a.계약일자,'') <> ''


	-- 계약상태 / 납입방법 재정의
	/*
	update	a 
	set		a.상태 = case when isnull(b.원수사계약상태,'') <> '' then b.시스템계약상태 else a.상태 end
	from	#수수료 as a
			inner join [gasys].[dbo].[원수사상태정의] as b on a.상태 = b.원수사계약상태
	where	isnull(a.상태,'') <> ''
	and		b.구분 in('계약','수수료')

	update	a 
	set		a.납입방법 = case when isnull(b.원수사계약상태,'') <> '' then b.시스템계약상태 else a.납입방법 end
	from	#수수료 as a
			inner join [gasys].[dbo].[원수사상태정의] as b on a.납입방법 = b.원수사계약상태
	where	isnull(a.납입방법,'') <> ''
	and		b.구분 = '납방'
	*/

	-- 불필요 데이터 삭제
	delete a from #수수료 as a where 제휴사구분 = '생보' and 경과회차 > 36
	delete a from #수수료 as a where 제휴사구분 = '손보' and 경과회차 > 12

	-- 결과 -----------------------------------------------------------------------------------------------------------------------
	select	@n마감일자 as 마감일자,a.수령사원코드 as 사원코드, b.사원명
	        ,a.제휴사 as 보험사코드,LTRIM(RTRIM(c.NM_CODE)) AS 보험사명
			,a.증권번호,a.상품명
			,a.상품구분 as 상품종류,a.차량번호,a.계약일자,a.최종납입일
			,a.상태 as 계약상태,a.납입방법,a.납입회차,a.보험료,a.환산보험료,a.초회수수료,a.유지수수료,a.환수수수료,a.자동차비례,a.자동차성과
	from	#수수료 as a
			inner join 사원마스터V as b (nolock) on a.수령사원코드 = b.사원코드
			inner join SY_HRCODE   as c (nolock) on a.제휴사 = c.CD_CODE AND c.CL_CODE = 'IS01' AND c.CD_CODE <> '*'
			inner join 사원수수료등급이력 as e (nolock) on a.수령사원코드 = e.사원코드
	WHERE	LEFT(@N마감일자,6) BETWEEN LEFT(E.시작일자,6) AND LEFT(E.종료일자,6)

END
