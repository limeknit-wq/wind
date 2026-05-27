

-- =============================================
-- Author:	임준용
-- Create date: 2017-11-20
-- Description:	증번별-수납리스트

-- exec P_M계약조회_증번별수납리스트 '00017','60837-50101'
-- =============================================
CREATE PROCEDURE [dbo].[P_M계약조회_증번별수납리스트]
(
	@보험사코드	varchar(15) = ''
	,@증권번호	varchar(50) = ''
)
AS
BEGIN
    SET NOCOUNT ON;

    select  납입회차 as 회차
            ,left(최종월도,4)+'-'+substring(최종월도,5,2) as 납입월도
            ,left(최종입금일,4)+'-'+substring(최종입금일,5,2)+'-'+right(최종입금일,2) as 납입일자
            ,입금보험료 as 보험료
    from    계약_수금마스터 (nolock)
    where   보험사코드 = @보험사코드
    and     증권번호 = @증권번호
    order by 납입회차 desc
END

