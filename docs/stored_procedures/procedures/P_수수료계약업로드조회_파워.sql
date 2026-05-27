

 -- 신전산 MegaNet 반영 완료

-- =============================================
-- Author: 김종진
-- Create date: 2016.11.10
-- Description:	파워인슈넷-수수료계약업로드조회

-- exec P_수수료계약업로드조회_파워 '20160510', '0000016', '전체', 'M820001'
-- =============================================
CREATE PROCEDURE [dbo].[P_수수료계약업로드조회_파워]
(
	@마감일자    varchar(10) = ''
	,@본부코드   varchar(20) = ''
	,@보험사코드 varchar(10) = ''
    ,@등록자     varchar(15) = ''
)
AS
BEGIN
	SET NOCOUNT ON;

    declare
		@n적용월	  varchar(10)
		,@n보험사코드 varchar(10)

	select @n보험사코드	= case when @보험사코드 = '전체' then '%%' else '%'+@보험사코드+'%' end
	select @n적용월     = left(@마감일자,6)
    
    /*
-- 0) 오류체크
	if exists(select 'X' from 수수료계약업로드 where isnull(지급구분, '') = @본부코드 and 적용월 = @n적용월 and 보험사 like @n보험사코드)
	begin
		return;
	end;
    */

-- 1) 업로드 데이터 조회 
    SELECT  '' as 확인
            ,x.적용월 ,x.수수료직급 ,x.수금사원 ,y.사원명 ,x.보험사
            , x.증권번호, x.계약일자, x.분급회차, x.보험료, x.환산보험료
            , x.지급구분, x.상품종류, x.환수수수료, x.수납구분, x.계약구분,x.납입방법,x.납기,x.등록자
	into	#tmp결과
    from    수수료계약업로드 AS x
            left outer join 사원마스터v AS y (nolock) ON x.수금사원 = y.사원코드
    where   지급구분 = @본부코드
    and     x.적용월 = @n적용월
    and		x.보험사 like @n보험사코드
    and     x.등록자 = @등록자

	-- 필수항목 업데이트 (사업단 입력기준 데이터)
    update  a
    set     a.수금사원 = b.수금사원코드
            ,a.사원명 = b.수금사원명
    from	#tmp결과 as a
            inner join 계약마스터_GA_2V b (nolock) on a.보험사 = b.제휴사 and a.증권번호 = b.증권번호
    where   a.적용월 = @n적용월
    and     isnull(a.수금사원,'') = ''
    and     isnull(a.지급구분, '') = @본부코드


    update  a
    set     a.계약일자 = b.계약일자
    from	#tmp결과 as a
            inner join 계약마스터_GA_2V b (nolock) on a.보험사 = b.제휴사 and a.증권번호 = b.증권번호
    where   a.적용월 = @n적용월
    and     isnull(a.계약일자,'') = ''
    and     isnull(a.지급구분, '') = @본부코드

	update	a
	set		a.상품종류 = isnull(b.상품종류,'')
	from	#tmp결과 as a
			inner join 계약마스터_GA_2V as b (nolock) on a.보험사 = b.제휴사 and a.증권번호 = b.증권번호
	where	isnull(a.상품종류,'') = ''
	and		isnull(a.지급구분, '') = @본부코드

	update	a
	set		a.보험료 = isnull(b.납입보험료,0)
	from	#tmp결과 as a
			inner join 계약마스터_GA_2V as b (nolock) on a.보험사 = b.제휴사 and a.증권번호 = b.증권번호
	where	isnull(a.보험료,0) = 0
	and		isnull(a.지급구분, '') = @본부코드

	update	a
	set		a.환산보험료 = isnull(b.환산보험료,0)
	from	#tmp결과 as a
			inner join 계약마스터_GA_2V as b (nolock) on a.보험사 = b.제휴사 and a.증권번호 = b.증권번호
	where	isnull(a.환산보험료,0) = 0
	and		isnull(a.지급구분, '') = @본부코드

    update	a
	set		a.계약구분 = case when b.계약구분 in('일반','자동차') then b.계약구분 else '장기' end
	from	#tmp결과 as a
			inner join 계약마스터_GA_2V as b (nolock) on a.보험사 = b.제휴사 and a.증권번호 = b.증권번호
	where	isnull(a.계약구분,'') = ''
	and		isnull(a.지급구분, '') = @본부코드

-- 2) 결과 
	select	a.확인
            ,a.적용월 as 마감월 ,a.수수료직급 as 구분,a.수금사원 as 사원코드,a.사원명 
			,a.보험사 as 보험사코드 ,LTRIM(RTRIM(b.NM_CODE)) AS 보험사명
            , a.증권번호, a.계약일자, a.분급회차 as 회차, a.보험료, a.환산보험료
            , a.지급구분, a.상품종류 as 상품보종, a.환수수수료, a.수납구분, a.계약구분,a.납입방법,a.납기,a.등록자
	from	#tmp결과 as a
            inner join SY_HRCODE b (nolock) on a.보험사 = b.CD_CODE
END
