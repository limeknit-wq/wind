-- =============================================
-- Author:		김진영
-- Create date: 2019.07.24
-- Description:	<Description,,>
-- =============================================

-- P_수입수수료_상세내역 '201907','ISR103','동양생명' 
CREATE PROCEDURE [dbo].[P_수입수수료_상세내역] 
	 @업적년월	 VARCHAR(6)  = ''
	,@보험사코드 VARCHAR(10) = ''
	,@보험사명   VARCHAR(50) = ''	
	
AS
BEGIN

	SET NOCOUNT ON;

	DECLARE  @본문  VARCHAR(MAX) = ''
			--,@사번1 VARCHAR(11) = '140710001'
			--,@사번2 VARCHAR(11) = '160220016'
			--,@사번3 VARCHAR(20) = 'admin';

	IF @보험사코드= 'ISR103'
	BEGIN 
		SET @본문 =	' SELECT A.*'
				+' ,(SELECT 사원명 FROM 사원마스터 D (NOLOCK) WHERE D.사원코드 = B.사원코드) 모집사원명 '
				+' ,(SELECT 사원명 FROM 사원마스터 E (NOLOCK) WHERE E.사원코드 = C.사원코드) 수금사원명 '
				+' FROM PAY_'+ @보험사명+ ' AS A WITH (NOLOCK)'
				+'      LEFT OUTER JOIN 사원_사용인코드 AS B WITH (NOLOCK)'
				+'           ON A.모집사원 = B.사용인코드'
				+'           AND B.보험사코드 = '''+@보험사코드+''' '
				+'           AND B.사원코드 NOT IN (''140710001'',''160220016'',''admin'') '
				+'      LEFT OUTER JOIN 사원_사용인코드 AS C WITH (NOLOCK)'
				+'           ON A.수금사원 = C.사용인코드'
				+'           AND C.보험사코드 = '''+@보험사코드+''' '
				+'           AND C.사원코드 NOT IN (''140710001'',''160220016'',''admin'') '
				+' WHERE A.업적년월 = ''' + @업적년월 +''' '
	END 
	ELSE BEGIN
		SET @본문 =	' SELECT A.*'
					+' ,(SELECT 사원명 FROM 사원마스터 (NOLOCK) WHERE 사원코드 = B.사원코드) 모집사원명 '
					+' ,(SELECT 사원명 FROM 사원마스터 (NOLOCK) WHERE 사원코드 = C.사원코드) 수금사원명 '
					+' FROM PAY_'+ @보험사명+ ' AS A WITH (NOLOCK)'
					+'      LEFT OUTER JOIN 사원_사용인코드 AS B WITH (NOLOCK)'
					+'           ON A.모집사원 = B.사용인코드'
					+'           AND B.보험사코드 = '''+@보험사코드+''' '
					+'           AND B.사원코드 NOT IN (''140710001'',''160220016'',''admin'') '  
					+'      LEFT OUTER JOIN 사원_사용인코드 AS C WITH (NOLOCK)'
					+'           ON A.수금사원 = C.사용인코드'
					+'           AND C.보험사코드 ='''+@보험사코드+''' '
					+'           AND C.사원코드 NOT IN (''140710001'',''160220016'',''admin'') ' 					
					+' WHERE A.업적년월 = ''' + @업적년월 +''' '
	END;

	EXEC (@본문);
END
