-- =============================================
-- Author:		S.H.J
-- Create date: 2016.05.23
-- Description:	FP코드조회

-- exec P_FPCodeList_FP코드조회 '0000000000','','','','',''
-- exec P_FPCodeList_FP코드조회 '0000000001',N'',N'',N'',N'F',N''

-- select * from F_ORG_TopDown('0000000000')
-- =============================================
create PROCEDURE [dbo].[P_FPCodeList_FP코드조회_백업_20200618]
@점포코드		AS NVARCHAR(10)
,@사용인코드	AS NVARCHAR(10)
,@사원코드		AS NVARCHAR(10)
,@사원명		AS NVARCHAR(50)
,@위해촉구분    as nvarchar(30)
,@보험사코드    as varchar(10)
,@재직구분	    as varchar(10)
AS
BEGIN
	
	SET NOCOUNT ON;

	set @위해촉구분 = isnull(@위해촉구분,'')
	set @보험사코드 = isnull(@보험사코드,'')
	set @재직구분 = isnull(@재직구분,'')

	SELECT	JC.사원코드			--사번
	,		HU.사원명			--성명(한글명)
	,       HU.재직구분명
	,		B.NM_CODE     보험사코드		--원수사
--	,		case when JC.보험사코드 = 'ISR108' then 
--	             case when isnull(JC.사용인코드,'') ='' then '' else '000'+JC.사용인코드 end
--			else JC.사용인코드 
--			end 사용인코드	--FP코드
	,		JC.사용인코드
	,		JC.위촉일자			--위촉일자
	,		JC.해촉일자			--해촉일자
	,		A.사업단명
	,       A.본부명
	,       A.지점명
	,		A.센터명
	,		A.팀명
	,       JC.비고
	into	#tmp
	FROM	사원_사용인코드	AS					JC
			INNER JOIN 사원마스터v			    HU	ON	JC.사원코드 = HU.사원코드
			INNER JOIN F_ORG_TopDown(@점포코드)	A	ON	HU.직상점포코드 = A.점포코드
			LEFT OUTER JOIN SY_HRCODE B ON B.CL_CODE = 'IS01' AND B.CD_CODE = JC.보험사코드 
			
	WHERE	JC.사용인코드	LIKE @사용인코드 + '%'
	AND		JC.사원코드		LIKE @사원코드 + '%'
	AND		HU.사원명		LIKE @사원명 + '%'
	and     JC.보험사코드   like @보험사코드+'%'

	ORDER BY A.순서3,B.NO_SORT 

	DELETE FROM #TMP WHERE ISNULL(사용인코드,'') = ''  --2019.06.13 김정기 추가 (사용인코드가 없으면 보일필요가 없다하여 delete 처리함(매트-진민희주임요청))
	IF  (@위해촉구분 = 'F') BEGIN --위촉
		DELETE FROM #TMP WHERE 해촉일자 <> '99991231'
	END
	ELSE IF  (@위해촉구분 = 'T') BEGIN 
		DELETE FROM #TMP WHERE 해촉일자 = '99991231'
	END
	
	if (@재직구분 <> '') begin -- 위해촉 구분 => 01:재직위촉/ 02:퇴직해촉

		 if(@재직구분 = '01')
			 select * from #tmp 
			 where 재직구분명 in ('위촉','재직')
					  
		 else 
			select * from #tmp
			 where 재직구분명 in ('해촉','퇴직') 
     end
	 else  
			 select * from #tmp 
				
					
END

