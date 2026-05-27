

-- =============================================
-- Author:	임준용
-- Create date: 2017.10.19
-- Description:	모바일 - 자동차만기리스트

-- select * from 자동차_계약마스터V

-- =============================================
CREATE PROCEDURE [dbo].[P_M자동차_만기리스트_상세]
(
    @계약코드	varchar(20) = ''
    ,@계약구분  varchar(20) = '' -- (구)계약,신계약
)
AS
BEGIN
	SET NOCOUNT ON;

	declare
        @n계약코드 numeric(18,0)

	set @n계약코드 = case when @계약코드 = '' then -1 else convert(numeric(18,0),@계약코드) end
    
    select	계약자,피보험자명,차량번호
            ,left(계약일자, 4)+'-'+substring(계약일자 ,5 ,2)+'-'+right(계약일자, 2) as 계약일자
            ,left(만기일자, 4)+'-'+substring(만기일자 ,5 ,2)+'-'+right(만기일자, 2) as 만기일자
            ,보험사명,증권번호,계약자휴대폰,모집사원,수금사원,영업조직
	from	자동차_계약마스터V
	where	계약코드 = @n계약코드
    and     구분 = @계약구분
END



