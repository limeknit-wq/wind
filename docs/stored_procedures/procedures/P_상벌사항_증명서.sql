 
-- ==================================================
-- Author:		임준용
-- Create date: 2017-01-04
-- Description:	사원별 상벌사항 등록/수정/삭제/조회

-- exec P_상벌사항_증명서 '130001'

-- select * from 사원경력상벌사항
-- select * from 공용코드 where 대표코드 = '80500'
-- ==================================================
create PROCEDURE [dbo].[P_상벌사항_증명서]
    @사원코드     varchar(15) = ''
AS
BEGIN
    SET NOCOUNT ON;

    select  a.사원코드
            ,(select NM_CODE from SY_HRCODE where CL_CODE = 'HU205' and CD_CODE = a.상벌코드) as 상벌명
            ,left(a.사고시작일자,4)+'-'+substring(a.사고시작일자,5,2)+'-'+right(a.사고시작일자,2) as 사고시작일자
            ,left(a.사고종료일자,4)+'-'+substring(a.사고종료일자,5,2)+'-'+right(a.사고종료일자,2) as 사고종료일자
            ,left(a.제재일자,4)+'-'+substring(a.제재일자,5,2)+'-'+right(a.제재일자,2) as 제재일자
            ,a.제재사항
    from    사원_경력상벌사항 a
    where   a.사원코드 = @사원코드
END

