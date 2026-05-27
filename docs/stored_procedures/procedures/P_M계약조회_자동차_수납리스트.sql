

-- =============================================
-- Author:	임준용
-- Create date: 2016-12-30
-- Description:	계약별-수납리스트 - 자동차

-- select * from 자동차_수납
-- select * from gasys.dbo.자동차_공용코드 where 대표코드 = '00007'
-- =============================================
CREATE PROCEDURE [dbo].[P_M계약조회_자동차_수납리스트]
(
	@계약코드 varchar(20) = ''
)
AS
BEGIN
	SET NOCOUNT ON;

    declare
        @n계약코드 numeric(18,0)

    set @n계약코드 = convert(numeric(18,0),@계약코드)

    select  a.회차
            ,(select 상세명칭 from gasys.dbo.자동차_공용코드 where 대표코드 = '00007' and 상세코드 = a.수납구분) as 수납구분
            ,left(a.영수일자,4)+'-'+substring(a.영수일자,5,2)+'-'+right(a.영수일자,2) as 영수일자
            ,left(a.분납일자,4)+'-'+substring(a.분납일자,5,2)+'-'+right(a.분납일자,2) as 분납일자
            ,left(a.최고일자,4)+'-'+substring(a.최고일자,5,2)+'-'+right(a.최고일자,2) as 최고일자
            ,a.보험료
    from    자동차_수납 a (nolock)
    where   a.계약번호 = @n계약코드
    order by 회차 desc
END





