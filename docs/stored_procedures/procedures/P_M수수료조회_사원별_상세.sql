
-- =============================================
-- Author:임준용
-- Create date: 2017-11-21
-- Description:	사원별 수수수료 상세

-- exec P_M수수료조회_사원별_상세 '2021-03','M214115','OVR수수료'
-- exec P_M수수료조회_사원별_상세 '2021-03','M214115','유지계약수수료'
-- =============================================
CREATE PROCEDURE [dbo].[P_M수수료조회_사원별_상세]
(
	@업적월		varchar(8) = ''
	,@사원코드	varchar(20) = ''
	,@구분		varchar(100) = ''
)
AS
BEGIN
	SET NOCOUNT ON;

	declare
		@n업적년월  varchar(6)
        ,@s본부코드 varchar(10)

    create table #TMP_기초(
        업적년월    varchar(10)
        ,사원코드   varchar(15)
        ,수수료명   varchar(100)
        ,수수료구분 varchar(50)
        ,지급구분   varchar(30)
        ,제휴사     varchar(30)
        ,제휴사명   varchar(100)
        ,지급액     numeric(18,0)
    )

	set @n업적년월 = replace(@업적월,'-','');
	set @n업적년월 = left(@n업적년월,6)

    select  @s본부코드 = 사업단
    from    사원마스터_시점별V (nolock) 
    where   @n업적년월 between left(시작년월,6) and left(종료년월,6)
    and     사원코드 = @사원코드

    -- 개인오픈일이 설정된 경우만 조회가능
    if not Exists(
        select  'X'
        from    마감마스터 (nolock)
        where   마감년월 = @n업적년월
        and     본부코드 = @s본부코드
        and     급여개인오픈일 <= convert(varchar(8),getdate(),112)
    )
    begin 
        return
    end -- End of if

    if @s본부코드 = '0000000003'
    begin
        insert into #TMP_기초(
            업적년월,사원코드,수수료명,수수료구분,제휴사,제휴사명,지급구분,지급액
        )
        select  업적년월,사원코드,수수료명,수수료구분,제휴사,제휴사명,지급구분,지급액
        from    수수료상세_사원_메가리치V (nolock)
        where   업적년월 = @n업적년월
        and     사원코드 = @사원코드
    end
    else
    begin
        insert into #TMP_기초(
            업적년월,사원코드,수수료명,수수료구분,제휴사,제휴사명,지급구분,지급액
        )
        select  업적년월,사원코드,수수료명,수수료구분,제휴사,제휴사명,지급구분,지급액
        from    수수료상세_사원V (nolock)
        where   업적년월 = @n업적년월
        and     사원코드 = @사원코드
    end -- End of if-else

	if @구분 = '신계약수수료'
	begin
		select	제휴사명 as 항목
                ,count(*) as 건수
                ,sum(지급액) as 금액
		from	#TMP_기초
		where	수수료명 in('초회수수료','')
		and		수수료구분 = 'FC'
		group by 제휴사,제휴사명
	end; -- end of 신계약수수료

	if @구분 = '유지계약수수료'
	begin
		select	제휴사명 as 항목
                ,count(*) as 건수
                ,sum(지급액) as 금액
		from	#TMP_기초
		where	수수료구분	= 'FC'
		and		수수료명	in ('유지수수료')
		and		지급액		<> 0
		group by 제휴사,제휴사명
	end; -- end of 유지수수료

	if @구분 = 'OVR수수료'
	begin
		select	수수료명 + '(' + 수수료구분 + ')' as 항목
                ,'' as 건수
                ,sum(지급액) as 금액
        from	#TMP_기초
		where	수수료구분	not in ('FC', '예외처리')
		and		지급구분	in ('지급', '환수')
		group by 수수료명,수수료구분
	end; -- end of OVR수수료

	if @구분 = '기타수수료'
	begin
		select	수수료명 as 항목
                ,'' as 건수
                ,sum(지급액) as 금액
		from	#TMP_기초
		where	지급구분 in ('지급','환수')
		and		수수료명 = '기타수수료'
		group by 수수료명
	end; -- end of OVR수수료

    if @구분 = '과표합계'
	begin
        select  '예외과표' as 항목
                ,'' as 건수
                , isnull(sum(지급액), 0) as 금액
        from	pay_예외처리_수입v (nolock)
        where	업적년월 = @n업적년월
        and     수금사원 =  @사원코드
        and		과표여부 = 'Y'
		and		isnull(지급액,0) <> 0
	end; -- end of 과표합계
END

