
 -- 신전산 MegaNet 반영 완료

/********************************************************************************************
                          결과수수료Upload(표준)

1.화면 : 수수료>지급수수료>결과수수료Upload(표준)[Pay/PayExistAmtExlUploadF_STD.xfdl]

-- EXEC  P_수수료기유지금액Upload_표준 'I','20170831',''


-- exec P_수수료기유지금액Upload_표준 'i','202002','admin','M210443','ISR203','20190543690','4378-4_-__','무배당 무사고할인하이패스운전자보험(2종 금리연동형)(1910)','10000','10000','1','0','M210443',NULL,'0','0',NULL,NULL,NULL,'0','시상',NULL,'1',NULL,NULL
********************************************************************************************/

CREATE PROCEDURE [dbo].[P_수수료기유지금액Upload_표준](
	 @구분	         VARCHAR(1)   = 'I' -- I=insert, D=delete
	,@마감월         VARCHAR(8)   = ''  -- 마감월
	,@등록자         VARCHAR(15)  = ''  -- 등록자
	,@수금사원코드   VARCHAR(15)  = ''
	,@보험사코드     VARCHAR(20)  = ''
    ,@증권번호       VARCHAR(50)  = ''
	,@계약일자       VARCHAR(8)   = ''
	,@상품명         VARCHAR(100) = ''
	,@보험료         VARCHAR(50)  = ''
	,@환산보험료     VARCHAR(50)  = ''
	,@지급회차       VARCHAR(10)  = ''
	,@지급수수료     VARCHAR(50)  = ''
	,@사업단장코드   VARCHAR(15)  = ''
	,@지사장코드     VARCHAR(15)  = ''
	,@지점장코드     VARCHAR(15)  = ''
	,@팀장코드       VARCHAR(15)  = ''
	,@유치자코드     VARCHAR(15)  = '' --2018.03.13 추가
	,@사업단장수수료 VARCHAR(50)  = ''
	,@지사장수수료   VARCHAR(50)  = ''
	,@지점장수수료   VARCHAR(50)  = ''
	,@팀장수수료     VARCHAR(50)  = ''
	,@유치자수수료   VARCHAR(50)  = '' --2018.03.13 추가
	,@SEQ            VARCHAR(50)  = ''
	,@계약자명       VARCHAR(100) = ''
	,@상품종류       VARCHAR(100) = ''
	,@센터장코드	 varchar(15) = '' -- 2020.06.26 추가
	,@센터장수수료   VARCHAR(50)  = ''
)	
AS
BEGIN
	SET NOCOUNT ON;

	IF @구분 = 'D'
	BEGIN

		DELETE x
		FROM   수수료기유지지급액업로드_표준 AS x
		WHERE  마감월 =  LEFT(@마감월,6)
		AND    등록자 = @등록자

	END -- end of IF : D

	IF @구분 = 'I'
	BEGIN
		DECLARE  @nMsg            VARCHAR(600) = '' 
				,@n증권번호       VARCHAR(50) = '' 
				,@n지급회차       INT = 0
				,@n지급수수료     NUMERIC(18,0) = 0
				,@n사업단장수수료 NUMERIC(18,0) = 0
				,@n지사장수수료   NUMERIC(18,0) = 0
				,@n지점장수수료   NUMERIC(18,0) = 0
				,@n센터장수수료   NUMERIC(18,0) = 0
				,@n팀장수수료     NUMERIC(18,0) = 0
				,@n보험료         NUMERIC(18,0) = 0
				,@n환산보험료     NUMERIC(18,0) = 0
				,@n유치자수수료   NUMERIC(18,0) = 0

        --사번코드 공백처리
	    IF @사업단장코드  = '0'  SET @사업단장코드  = '';
	    IF @지사장코드    = '0'	 SET @지사장코드    = '';
	    IF @지점장코드    = '0'	 SET @지점장코드    = '';
	    IF @센터장코드    = '0'  SET @센터장코드    = '';
		IF @팀장코드      = '0'  SET @팀장코드      = '';
		IF @유치자코드    = '0'  SET @유치자코드    = '';
		SET @보험사코드 =  ISNULL(@보험사코드,'');
		
		-- 숫자 데이터 값 정의 ----------------------------------------------------------------------------

        SET @지급회차 = ISNULL(@지급회차,'')
        SET @지급수수료 = ISNULL(@지급수수료,'')
        SET @사업단장수수료 = ISNULL(@사업단장수수료,'')
        SET @지사장수수료 = ISNULL(@지사장수수료,'')
        SET @지점장수수료 = ISNULL(@지점장수수료,'')
        SET @센터장수수료 = ISNULL(@센터장수수료,'')
		SET @팀장수수료 = ISNULL(@팀장수수료,'')
        SET @유치자수수료 = ISNULL(@유치자수수료,'')
        SET @보험료 = ISNULL(@보험료,'')
        SET @환산보험료 = ISNULL(@환산보험료,'')

		BEGIN TRY
			IF @지급회차       IN ('','undefinded')	 SET @n지급회차       = 0	ELSE  SET @n지급회차       = CONVERT(INT,@지급회차)
			IF @지급수수료     IN ('','undefinded')	 SET @n지급수수료     = 0	ELSE  SET @n지급수수료     = CONVERT(NUMERIC(18,0),@지급수수료)
			IF @사업단장수수료 IN ('','undefinded')	 SET @n사업단장수수료 = 0	ELSE  SET @n사업단장수수료 = CONVERT(NUMERIC(18,0),@사업단장수수료)
			IF @지사장수수료   IN ('','undefinded')	 SET @n지사장수수료   = 0	ELSE  SET @n지사장수수료   = CONVERT(NUMERIC(18,0),@지사장수수료)
			IF @지점장수수료   IN ('','undefinded')	 SET @n지점장수수료   = 0	ELSE  SET @n지점장수수료   = CONVERT(NUMERIC(18,0),@지점장수수료)
			IF @센터장수수료   IN ('','undefinded')	 SET @n센터장수수료   = 0	ELSE  SET @n센터장수수료   = CONVERT(NUMERIC(18,0),@센터장수수료)
			IF @팀장수수료     IN ('','undefinded')	 SET @n팀장수수료     = 0	ELSE  SET @n팀장수수료     = CONVERT(NUMERIC(18,0),@팀장수수료)
			IF @유치자수수료   IN ('','undefinded')  SET @n유치자수수료   = 0	ELSE  SET @n유치자수수료   = CONVERT(NUMERIC(18,0),@유치자수수료)
			IF @보험료         IN ('','undefinded')	 SET @n보험료         = 0	ELSE  SET @n보험료         = CONVERT(NUMERIC(18,0),@보험료)
			IF @환산보험료     IN ('','undefinded')	 SET @n환산보험료     = 0	ELSE  SET @n환산보험료     = CONVERT(NUMERIC(18,0),@환산보험료)
		END TRY
		BEGIN CATCH
		    SELECT @nMsg  = '[증권번호]:'+@증권번호+' 에러가 발생 하였습니다.!'
                                +char(13)+'[지급회차 : '+@지급회차+'] ,[지급수수료 : '+@지급수수료+']'
                                +char(13)+',[사업단장수수료 : '+@사업단장수수료+'] ,[지사장수수료 : '+@지사장수수료+']'
                                +char(13)+',[지점장수수료 : '+@지점장수수료+'] ,[센터장수수료 : '+@센터장수수료+'], [팀장수수료 : '+@팀장수수료+']'
                                +char(13)+',[유치자수수료 : '+@유치자수수료+'] ,[보험료 : '+@보험료+']'
                                +char(13)+',[환산보험료 : '+@환산보험료+']'
			Raiserror(@nMsg,16, 1, '', '', '')
			RETURN
		END CATCH

		-- 증권번호 공백값인 경우 강제 부여 ------------------------------------------------------------------------
		IF @증권번호 = ''
		BEGIN
			SET @n증권번호 = LEFT(@마감월,6)+'-'+@SEQ
		END
		ELSE BEGIN
			SET @n증권번호 = @증권번호
		END -- end of if~else

		--보험사명 재설정
		IF @보험사코드 = '미래에셋'     SET @보험사코드 = '미래에셋생명';
		IF @보험사코드 = '알리안츠생명' SET @보험사코드 = 'ABL생명';
		IF @보험사코드 = '메리츠'       SET @보험사코드 = '메리츠화재';
		IF @보험사코드 = '동부화재'     SET @보험사코드 = 'DB손보';

        --IF LEFT(@보험사코드,1) <> '0'  SET @보험사코드 = isnull((SELECT 보험사코드 FROM 보험사코드 (NOLOCK) WHERE 보험사명 = @보험사코드),@보험사코드)

        IF LEFT(@보험사코드,1) NOT IN ('0','I')
        BEGIN
        	SET @보험사코드 = ISNULL((SELECT CD_CODE 
        	                            FROM SY_HRCODE (NOLOCK) 
        	                           WHERE LTRIM(RTRIM(NM_CODE)) = @보험사코드 AND CL_CODE = 'IS01' AND CD_CODE <> '*'
        							   ),@보험사코드)
        END

		-- Insert --------------------------------------------------------------------------------------
		INSERT INTO 수수료기유지지급액업로드_표준(마감월,수금사원코드,보험사코드,증권번호,계약일자,상품명,보험료,환산보험료,지급회차,지급수수료
	                                              ,사업단장코드,지사장코드,지점장코드,센터장코드,팀장코드 ,유치자코드
												  ,사업단장수수료,지사장수수료,지점장수수료,센터장수수료,팀장수수료, 유치자수수료
												  ,계약자명,상품종류,등록자)
			SELECT LEFT(@마감월,6),
			       @수금사원코드
				  ,@보험사코드
			      ,@n증권번호, REPLACE(@계약일자,'-',''),@상품명,@n보험료,@n환산보험료,@n지급회차,@n지급수수료
	              ,@사업단장코드,@지사장코드,@지점장코드,@센터장코드,@팀장코드 ,@유치자코드
				  ,@n사업단장수수료,@n지사장수수료,@n지점장수수료,@n센터장수수료,@n팀장수수료 ,@n유치자수수료
				  ,@계약자명, @상품종류, @등록자

	END -- end of IF : I

END

