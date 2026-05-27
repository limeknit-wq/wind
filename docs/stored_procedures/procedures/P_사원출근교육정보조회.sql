 
-- =============================================
-- Author:  
-- Create date: 2015.05.26
-- Description:	사원출근교육정보 조회

-- exec P_사원출근교육정보조회 'S', '202002', '0000000008'
-- exec P_사원출근교육정보조회 'L', '202002', '0000000000'
-- select * from 사원출근교육정보
-- =============================================
CREATE PROCEDURE [dbo].[P_사원출근교육정보조회](
	  @구분		varchar(1) = 'L' -- L:리스트조회, S:집계조회
	, @영업월	varchar(8) = ''
	, @점포코드 varchar(10) = '' 
--	, @사원코드 varchar(15) = ''
)
AS
BEGIN
    SET NOCOUNT ON;
	 

    select   사원코드,사원명, a.소속조직명
    into    #TMP_대상사원
    from    사원마스터v a(nolock)
    inner join F_ORG_TopDown(@점포코드) org on org.점포코드 = a.직상점포코드 
	 

	if @구분 = 'L'
	begin
        select  '정상' as 영업일확인, '정상' as 사원코드확인, '정상' as 사원중복확인
                , a.영업일, a.사원코드, b.사원명
                , a.출근구분 as 출근여부, a.교육구분 as 교육참석, a.비고
                , b.소속조직명  as 조직정보
        from    사원출근교육정보 as a (nolock)
        inner join
                #TMP_대상사원 as b
        on      a.사원코드 = b.사원코드
        where   left(a.영업일, 6) = @영업월
        order by a.사원코드, a.영업일
    end -- end of if : L

    if @구분 = 'S'
    begin
        select  left(@영업월, 6) as 영업일, x.사원코드, x.출근일수, x.교육참석일수
                , (select 사원명 from 사원마스터 (nolock) where 사원코드 = x.사원코드) as 사원명
        from (
            select  a.사원코드
                    , sum(case when a.출근구분 = '출근' then 1 else 0 end) as 출근일수
                    , sum(case when a.교육구분 = '참석' then 1 else 0 end) as 교육참석일수
            from    사원출근교육정보 as a (nolock)
            inner join
                    #TMP_대상사원 as b
            on      a.사원코드 = b.사원코드
            where left(영업일, 6) = @영업월
            group by a.사원코드
        ) as x
    end -- end of if : S
END