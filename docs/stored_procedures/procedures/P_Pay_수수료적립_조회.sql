-- =============================================
-- Author:		오종민
-- Create date: 2017.08.03
-- Description:	FC 적립금관리 - 조회

-- select * from Pay_수수료적립v

-- 신메가 이관
-- =============================================
CREATE PROCEDURE [dbo].[P_Pay_수수료적립_조회](
	@구분			varchar(2)	= 'm'
	, @사원코드		varchar(10)	= ''
	, @적립구분		varchar(10)	= ''
	, @점포코드		varchar(10)	= ''
	, @시작일자		varchar(8)	= ''
	, @종료일자		varchar(8)	= ''
)
AS
BEGIN
    SET NOCOUNT ON;

    select @사원코드 = isnull(@사원코드, '')

    if @구분 = 'm'  ----------------------------- // 사원별 집계
    begin

        select  a.사원코드, max(적립일자) 적립일자, count(*) 건수
        into    #적립최종리스트
        from    수수료적립v as a (nolock)
        inner join
                사원마스터V b (nolock)
        on      a.사원코드 = b.사원코드
        inner join
                F_ORG_TopDown(@점포코드) c
        on      b.직상점포코드 = c.점포코드
        where   적립일자 <= @종료일자
        and     a.사원코드 like @사원코드 + '%'
        group by a.사원코드

        select  a.사원코드, a.사원명, a.적립구분, b.사업단명, b.본부명, b.지점명
                ,b.센터명 , b.팀명, d.건수, a.전월잔액, a.당월잔액
        from    수수료적립v as a (nolock)
        inner join
                사원마스터V b (nolock)
        on      a.사원코드 = b.사원코드
        inner join
                F_ORG_TopDown(@점포코드) c
        on      b.직상점포코드 = c.점포코드
        inner join
                #적립최종리스트 d
        on      b.사원코드 = d.사원코드
        where   a.적립일자 = d.적립일자
   end

    if @구분 = 't'   ----------------------------- // 사원별 상세
    begin
        select  적립일자, a.사원코드, a.사원명, a.적립구분, a.전월잔액, a.금액
                ,a.당월잔액, a.재지급일, a.비고
                ,a.적립_본부코드 as 본부코드
                ,b.사업단명,b.본부명,b.지점명,b.센터명,b.팀명
        from    수수료적립v as a (nolock)
        inner join
                사원마스터V as b (nolock)
        on      a.사원코드 = b.사원코드
        where   a.사원코드 = @사원코드
        --and		a.적립구분 = @적립구분
        order by a.적립일자 desc
	end

    if @구분 = 'da'
    begin
        select  a.적립일자, a.사원코드, a.사원명, a.적립구분, a.전월잔액, a.금액
                , a.당월잔액, a.재지급일, a.비고
                , a.적립_본부코드 as 본부코드
                ,b.사업단명,b.본부명,b.지점명,b.센터명,b.팀명
        from    수수료적립v as a (nolock)
        inner join
                사원마스터V b (nolock)
        on      a.사원코드 = b.사원코드
        inner join
                F_ORG_TopDown(@점포코드) c
        on      b.직상점포코드 = c.점포코드
        where   a.적립일자 between @시작일자 and @종료일자
        order by a.사원코드,a.적립일자 desc
    end
END

