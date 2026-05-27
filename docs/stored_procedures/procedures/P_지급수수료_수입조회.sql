
-- =============================================
-- Author:	김종진
-- Create date: 2016.01.16
-- Description:	수입-지급수수료조회

-- exec P_지급수수료_수입조회 '20151231','0000767','장기'
-- =============================================
CREATE PROCEDURE [dbo].[P_지급수수료_수입조회]
(
	@업적년월	varchar(10) = ''
	,@본부코드	varchar(10) = ''
	,@상품구분	varchar(20) = ''
)
AS
BEGIN
	SET NOCOUNT ON;

	-- 조회대상
	select	증권번호,계약일자,보험사코드,사원코드,상품종류,보종,납입방법,상품명,보험료,환산보험료,납입회차,납입구분 as 상태,차량번호
			,영수일자,초회수수료 as 수입초회수수료,유지수수료 as 수입유지수수료,환수수수료 as 수입환수수수료,일반성과 as 수입일반성과,납입구분
			,0 as 수입일반비례,자동차비례 as 수입자동차비례 ,자동차성과 as 수입자동차성과
			,0 as 초회수수료 ,0 as 유지수수료 ,0 as 환수수수료 ,0 as 팀장수수료 ,0 as 지점장수수료 ,0 as 본부장수수료
			,FC지급율 ,팀장지급율 ,지점장지급율 ,본부장지급율
	into	#tmp결과
	from	지급_사업단계약업로드 as a (nolock)
	where	본부코드 = @본부코드
	and		업적년월 = @업적년월
	--and		계약일자 >= '20150301'
	and		(초회수수료 <> 0 or 유지수수료 <> 0 or 환수수수료 <> 0)

/*
	select	증권번호,계약일자,보험사코드,사원코드
			,min(상품종류) 상품종류 ,min(보종) 보종 ,min(납입방법) 납입방법 ,min(상품명) 상품명 ,min(보험료) 보험료 ,min(차량번호) 차량번호
			,min(환산보험료) 환산보험료 ,min(납입회차) 납입회차 ,min(납입구분) 납입구분 ,min(영수일자) 영수일자 ,min(납입구분) 상태
			,min(FC지급율) FC지급율 ,min(팀장지급율) 팀장지급율 ,min(지점장지급율) 지점장지급율 ,min(본부장지급율) 본부장지급율
			,sum(초회수수료) 수입초회수수료 ,sum(유지수수료) 수입유지수수료 ,sum(환수수수료) 수입환수수수료 ,sum(일반성과) 수입일반성과 ,sum(자동차비례) 수입자동차비례 ,sum(자동차성과) 수입자동차성과
			,0 as 초회수수료 ,0 as 유지수수료 ,0 as 환수수수료 ,0 as 팀장수수료 ,0 as 지점장수수료 ,0 as 본부장수수료
	into	#tmp결과
	from	지급_사업단계약업로드 as a (nolock)
	where	본부코드 = @본부코드
	and		업적년월 = @업적년월
	and		계약일자 >= '20150301'
	and		(초회수수료 <> 0 or 유지수수료 <> 0 or 환수수수료 <> 0)
	group by 증권번호,계약일자,보험사코드,사원코드
*/

	if @상품구분 = '장기'
		delete a from #tmp결과 as a where 상품종류 <> '장기'

	if @상품구분 <> '장기'
		delete a from #tmp결과 as a where 상품종류 = '장기'

	select	계약일자,사원코드,제휴사,증권번호,수수료명,지급액 
	into	#tmp지급수수료
	from	수수료상세_사원 (nolock)
	where	본부코드 = @본부코드
	and		업적년월 = @업적년월

	-- 지급수수료
	update	a
	set		a.초회수수료 = b.지급액
	from	#tmp결과 as a
			join
			#tmp지급수수료 as b
			on a.계약일자 = b.계약일자 and a.보험사코드 = b.제휴사 and a.증권번호 = b.증권번호
	where	b.수수료명 IN ('초회수수료','모집수수료')

	update	a
	set		a.유지수수료 = b.지급액
	from	#tmp결과 as a
			join
			#tmp지급수수료 as b
			on a.계약일자 = b.계약일자 and a.보험사코드 = b.제휴사 and a.증권번호 = b.증권번호
	where	b.수수료명 IN ('유지수수료','계약관리수수료')

	update	a
	set		a.환수수수료 = b.지급액
	from	#tmp결과 as a
			join
			#tmp지급수수료 as b
			on a.계약일자 = b.계약일자 and a.보험사코드 = b.제휴사 and a.증권번호 = b.증권번호
	where	b.수수료명 = '환수수수료'

	update	a
	set		a.팀장수수료 = b.지급액
	from	#tmp결과 as a
			join
			#tmp지급수수료 as b
			on a.계약일자 = b.계약일자 and a.보험사코드 = b.제휴사 and a.증권번호 = b.증권번호
	where	b.수수료명 = '팀장수수료'

	update	a
	set		a.지점장수수료 = b.지급액
	from	#tmp결과 as a
			join
			#tmp지급수수료 as b
			on a.계약일자 = b.계약일자 and a.보험사코드 = b.제휴사 and a.증권번호 = b.증권번호
	where	b.수수료명 = '지점장수수료'

	update	a
	set		a.본부장수수료 = b.지급액
	from	#tmp결과 as a
			join
			#tmp지급수수료 as b
			on a.계약일자 = b.계약일자 and a.보험사코드 = b.제휴사 and a.증권번호 = b.증권번호
	where	b.수수료명 = '본부장수수료'

	-- 결과
	select	 a.사원코드 ,b.사원명 ,a.계약일자 ,c.NM_CODE 보험사명 ,a.증권번호 ,a.상태
			,a.상품종류 ,a.보종 ,a.납입방법 ,a.상품명 ,a.차량번호 ,a.보험료 
			,a.환산보험료 ,a.납입회차 ,a.납입구분 ,a.영수일자
			,a.수입초회수수료 ,a.수입유지수수료 ,a.수입환수수수료 ,a.수입일반성과 ,a.수입자동차비례 ,a.수입자동차성과
			,a.FC지급율,a.초회수수료 ,a.유지수수료 ,a.환수수수료 ,a.팀장지급율 ,a.팀장수수료 ,a.지점장지급율 ,a.지점장수수료 ,a.본부장지급율 ,a.본부장수수료
			,b.본부명 ,b.지점명 ,b.센터명
	from	#tmp결과 as a
	INNER JOIN
			사원마스터V as b (nolock)
	on		a.사원코드 = b.사원코드
	INNER JOIN
			SY_HRCODE as c (nolock)
	on		a.보험사코드 = c.CD_CODE
	AND		C.CL_CODE = 'IS01'


END
