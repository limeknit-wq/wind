

/******************************************************
-- 작성일	:	2019.05.10
-- 작성자	:	B.S.H
-- 설명		:	예외처리 지급 화면

-- 변경이력	: 
-- 참고사항	: 
     1.기타지급/공제 : RAW_기타공제_엑셀     -> Pay_지급수수료_예외처리_지급공제(구분명 = '기타공제')
	 2.기타지급/공제 : RAW_조서상선지급_엑셀 -> Pay_지급수수료_예외처리_지급공제(구분명 = '조서상선지급(생보)/(손보)')

	 3.구분명 : SELECT * FROM SY_HRCODE WHERE CL_CODE = 'IS330'

-- Drop Proc P_Pay_지급수수료_예외처리_지급공제_저장_백업_20190826

-- EXEC P_Pay_지급수수료_예외처리_지급공제_저장_백업_20190826 'S','201904','0000000001','10001',''
*******************************************************/
CREATE proc [dbo].[P_Pay_지급수수료_예외처리_지급공제_저장_백업_20190826]
	@지급년월     varchar(6) = '',
	@사원코드     varchar(10)='',

	@Column0      varchar(18)='',
	@Column1      varchar(18)='',
	@Column2      varchar(18)='',
	@Column3      varchar(18)='',
	@Column4      varchar(18)='',
	@Column5      varchar(18)='',
	@Column6      varchar(18)='',
	@Column7      varchar(18)='',
	@Column8      varchar(18)='',
	@Column9      varchar(18)='',
	@Column10     varchar(18)='',
	 
	@Column11      varchar(18)='',
	@Column12      varchar(18)='',
	@Column13      varchar(18)='',
	@Column14      varchar(18)='',
	@Column15      varchar(18)='',
	@Column16      varchar(18)='',
	@Column17      varchar(18)='',
	@Column18      varchar(18)='',
	@Column19      varchar(18)='',
	@Column20      varchar(18)='',
	 
	@Column21      varchar(18)='',
	@Column22      varchar(18)='',
	@Column23      varchar(18)='',
	@Column24      varchar(18)='',
	@Column25      varchar(18)='',
	@Column26      varchar(18)='',
	@Column27      varchar(18)='',
	@Column28      varchar(18)='',
	@Column29      varchar(18)='',
	@Column30      varchar(18)='',
 
	@Column31      varchar(18)='',
	@Column32      varchar(18)='',
	@Column33      varchar(18)='',
	@Column34      varchar(18)='',
	@Column35      varchar(18)='',
	@Column36      varchar(18)='',
	@Column37      varchar(18)='',
	@Column38      varchar(18)='',
	@Column39      varchar(18)='',
	@Column40      varchar(18)='',

--	@Column0      numeric(18,0)=0,
--	@Column1      numeric(18,0)=0,
--	@Column2      numeric(18,0)=0,
--	@Column3      numeric(18,0)=0,
--	@Column4      numeric(18,0)=0,
--	@Column5      numeric(18,0)=0,
--	@Column6      numeric(18,0)=0,
--	@Column7      numeric(18,0)=0,
--	@Column8      numeric(18,0)=0,
--	@Column9      numeric(18,0)=0,
--	@Column10      numeric(18,0)=0,
--	 
--	@Column11      numeric(18,0)=0,
--	@Column12      numeric(18,0)=0,
--	@Column13      numeric(18,0)=0,
--	@Column14      numeric(18,0)=0,
--	@Column15      numeric(18,0)=0,
--	@Column16      numeric(18,0)=0,
--	@Column17      numeric(18,0)=0,
--	@Column18      numeric(18,0)=0,
--	@Column19      numeric(18,0)=0,
--	@Column20      numeric(18,0)=0,
--	 
--	@Column21      numeric(18,0)=0,
--	@Column22      numeric(18,0)=0,
--	@Column23      numeric(18,0)=0,
--	@Column24      numeric(18,0)=0,
--	@Column25      numeric(18,0)=0,
--	@Column26      numeric(18,0)=0,
--	@Column27      numeric(18,0)=0,
--	@Column28      numeric(18,0)=0,
--	@Column29      numeric(18,0)=0,
--	@Column30      numeric(18,0)=0,
-- 
--	@Column31      numeric(18,0)=0,
--	@Column32      numeric(18,0)=0,
--	@Column33      numeric(18,0)=0,
--	@Column34      numeric(18,0)=0,
--	@Column35      numeric(18,0)=0,
--	@Column36      numeric(18,0)=0,
--	@Column37      numeric(18,0)=0,
--	@Column38      numeric(18,0)=0,
--	@Column39      numeric(18,0)=0,
--	@Column40      numeric(18,0)=0,
	@등록사원코드  varchar(10) = '',
	@항목구분      varchar(10) = '' --10001(기타공제),10002(조서상선지급(생보)),10003(조서상선지급(손보))
as
  set nocount on;

      DECLARE  @MSG           VARCHAR(100) = ''
	          ,@점포코드      VARCHAR(10)  = ''
	          ,@점포명        VARCHAR(100) = ''
              ,@구분명        VARCHAR(50) = ''
              ,@구분코드_손보 VARCHAR(10) = ''
              ,@구분명_손보   VARCHAR(50) = ''
		      ,@보험사코드    VARCHAR(10) = 'ISR112'  --DEFAULT VALUE(메트라이프)

    set @항목구분 = isnull(@항목구분,'');
	
     /**************************************************************************************
	                                1.마감체크 (시작)
     ***************************************************************************************/
    --01.2019.05월 이전 수수료는 집계 불가!
	------------------------------------------------------------------------------------//시작
    IF @지급년월 <= '201905' 
    BEGIN
		RAISERROR('지급년월 [2019.05] 이전 자료 [저장]할 수 없습니다...',16, 1, '', '', '')
		RETURN
    END
	------------------------------------------------------------------------------------//끝

    --02. 마감 체크
	------------------------------------------------------------------------------------//시작
    IF EXISTS(SELECT 'X' 
                FROM SY_마감관리_지사수수료_정산마감 (NOLOCK)
               WHERE 지급년월 = @지급년월
                 AND 보험사코드 = 'EX00030'      --예외처리(기타공제) : EX00030
				 AND 마감구분 = '지급'
                 AND 수수료정산 = 'T')
    BEGIN
         SET @MSG = '[지급년월 : ' + @지급년월 + ' ] : [예외처리(기타공제)] 마감처리되었습니다. '
         RAISERROR(@MSG,16, 1, '', '', '')
         RETURN
    END
	------------------------------------------------------------------------------------//끝
     /**************************************************************************************
	                                1.마감체크 (끝)
     ***************************************************************************************/


	
	 --항목조회
     select @지급년월 AS 지급년월,@사원코드 AS 사원코드,항목코드,('['+수당항목명+']') AS 항목필드, 수당항목명,
            '@Column'+ convert(varchar(2),(ROW_NUMBER() over(order by 항목구분,지급일자,항목코드) -1)) as 컬럼명, 0 금액
       into #tmp_항목관리 
       from Pay_예외처리_지급_마스터v a  
      where 업적년월 = @지급년월
        and 항목구분 = @항목구분
      ORDER BY 항목구분, 지급일자, 항목코드   

	
          -- 변수값과 실제값 변경적용...//////////////////////////////////////////////////////////////
             update a set 금액 = isnull(convert(numeric(18,0),@Column0),0) from #tmp_항목관리 a where 컬럼명 = '@Column0'
             update a set 금액 = isnull(convert(numeric(18,0),@Column1),0)  from #tmp_항목관리 a where 컬럼명 = '@Column1'
             update a set 금액 = isnull(convert(numeric(18,0),@Column2),0)  from #tmp_항목관리 a where 컬럼명 = '@Column2'
             update a set 금액 = isnull(convert(numeric(18,0),@Column3),0)  from #tmp_항목관리 a where 컬럼명 = '@Column3'
             update a set 금액 = isnull(convert(numeric(18,0),@Column4),0)  from #tmp_항목관리 a where 컬럼명 = '@Column4'
             update a set 금액 = isnull(convert(numeric(18,0),@Column5),0)  from #tmp_항목관리 a where 컬럼명 = '@Column5'
             update a set 금액 = isnull(convert(numeric(18,0),@Column6),0)  from #tmp_항목관리 a where 컬럼명 = '@Column6'
             update a set 금액 = isnull(convert(numeric(18,0),@Column7),0)  from #tmp_항목관리 a where 컬럼명 = '@Column7'
             update a set 금액 = isnull(convert(numeric(18,0),@Column8),0)  from #tmp_항목관리 a where 컬럼명 = '@Column8'
             update a set 금액 = isnull(convert(numeric(18,0),@Column9),0)  from #tmp_항목관리 a where 컬럼명 = '@Column9'
             update a set 금액 = isnull(convert(numeric(18,0),@Column10),0) from #tmp_항목관리 a where 컬럼명 = '@Column10'
             update a set 금액 = isnull(convert(numeric(18,0),@Column11),0) from #tmp_항목관리 a where 컬럼명 = '@Column11'
             update a set 금액 = isnull(convert(numeric(18,0),@Column12),0) from #tmp_항목관리 a where 컬럼명 = '@Column12'
             update a set 금액 = isnull(convert(numeric(18,0),@Column13),0) from #tmp_항목관리 a where 컬럼명 = '@Column13'
             update a set 금액 = isnull(convert(numeric(18,0),@Column14),0) from #tmp_항목관리 a where 컬럼명 = '@Column14'
             update a set 금액 = isnull(convert(numeric(18,0),@Column15),0) from #tmp_항목관리 a where 컬럼명 = '@Column15'
             update a set 금액 = isnull(convert(numeric(18,0),@Column16),0) from #tmp_항목관리 a where 컬럼명 = '@Column16'
             update a set 금액 = isnull(convert(numeric(18,0),@Column17),0) from #tmp_항목관리 a where 컬럼명 = '@Column17'
             update a set 금액 = isnull(convert(numeric(18,0),@Column18),0) from #tmp_항목관리 a where 컬럼명 = '@Column18'
             update a set 금액 = isnull(convert(numeric(18,0),@Column19),0) from #tmp_항목관리 a where 컬럼명 = '@Column19'
             update a set 금액 = isnull(convert(numeric(18,0),@Column20),0) from #tmp_항목관리 a where 컬럼명 = '@Column20'
             update a set 금액 = isnull(convert(numeric(18,0),@Column21),0) from #tmp_항목관리 a where 컬럼명 = '@Column21'
             update a set 금액 = isnull(convert(numeric(18,0),@Column22),0) from #tmp_항목관리 a where 컬럼명 = '@Column22'
             update a set 금액 = isnull(convert(numeric(18,0),@Column23),0) from #tmp_항목관리 a where 컬럼명 = '@Column23'
             update a set 금액 = isnull(convert(numeric(18,0),@Column24),0) from #tmp_항목관리 a where 컬럼명 = '@Column24'
             update a set 금액 = isnull(convert(numeric(18,0),@Column25),0) from #tmp_항목관리 a where 컬럼명 = '@Column25'
             update a set 금액 = isnull(convert(numeric(18,0),@Column26),0) from #tmp_항목관리 a where 컬럼명 = '@Column26'
             update a set 금액 = isnull(convert(numeric(18,0),@Column27),0) from #tmp_항목관리 a where 컬럼명 = '@Column27'
             update a set 금액 = isnull(convert(numeric(18,0),@Column28),0) from #tmp_항목관리 a where 컬럼명 = '@Column28'
             update a set 금액 = isnull(convert(numeric(18,0),@Column29),0) from #tmp_항목관리 a where 컬럼명 = '@Column29'
             update a set 금액 = isnull(convert(numeric(18,0),@Column30),0) from #tmp_항목관리 a where 컬럼명 = '@Column30'
             update a set 금액 = isnull(convert(numeric(18,0),@Column31),0) from #tmp_항목관리 a where 컬럼명 = '@Column31'
             update a set 금액 = isnull(convert(numeric(18,0),@Column32),0) from #tmp_항목관리 a where 컬럼명 = '@Column32'
             update a set 금액 = isnull(convert(numeric(18,0),@Column33),0) from #tmp_항목관리 a where 컬럼명 = '@Column33'
             update a set 금액 = isnull(convert(numeric(18,0),@Column34),0) from #tmp_항목관리 a where 컬럼명 = '@Column34'
             update a set 금액 = isnull(convert(numeric(18,0),@Column35),0) from #tmp_항목관리 a where 컬럼명 = '@Column35'
             update a set 금액 = isnull(convert(numeric(18,0),@Column36),0) from #tmp_항목관리 a where 컬럼명 = '@Column36'
             update a set 금액 = isnull(convert(numeric(18,0),@Column37),0) from #tmp_항목관리 a where 컬럼명 = '@Column37'
             update a set 금액 = isnull(convert(numeric(18,0),@Column38),0) from #tmp_항목관리 a where 컬럼명 = '@Column38'
             update a set 금액 = isnull(convert(numeric(18,0),@Column39),0) from #tmp_항목관리 a where 컬럼명 = '@Column39'
             update a set 금액 = isnull(convert(numeric(18,0),@Column40),0) from #tmp_항목관리 a where 컬럼명 = '@Column40'
          --/////////////////////////////////////////////////////////////////////////////////
    

	       /*
	       -- 금액 0 된거 삭제
		   DELETE A
		   FROM Pay_지급수수료_예외처리_지급공제 A
		        INNER JOIN #tmp_항목관리 B ON A.지급년월 = B.지급년월 AND A.구분코드 = @항목구분 AND A.사원코드 = B.사원코드 AND A.항목코드 = B.항목코드 AND B.금액 = 0
		   
		   -- 금액 0 건 삭제
		   DELETE FROM #tmp_항목관리 WHERE 금액 = 0;
		   
		   UPDATE A
		      SET A.지급공제액 = B.금액
			     ,A.수정자 = @등록사원코드
				 ,A.수정일자 = getdate()
		     FROM Pay_지급수수료_예외처리_지급공제 A
		          INNER JOIN #tmp_항목관리 B ON A.지급년월 = B.지급년월 AND A.구분코드 = @항목구분 AND A.사원코드 = B.사원코드 AND A.항목코드 = B.항목코드 
			WHERE ISNULL(A.지급공제액,0) <> B.금액		-- 금액이 틀린건만 처리
	       */
		 
		  --저장
		  --------------------------------------------------------------------------------------------------//시작
	       --10001(기타공제),10002(조서상선지급(생보)),10003(조서상선지급(손보))
	       IF @항목구분 = '10001'  
	       BEGIN
	       	    SET @구분명 = '기타공제'  
           END
           ELSE IF @항목구분 = '10002'
	       BEGIN
	       	   SET @구분명 = '조서상선지급(생보)'
	       END
		   ELSE IF @항목구분 = '10003'
	       BEGIN
	       	    SET @구분명 = '조서상선지급(손보)'
           END

          --저장 (삭제 후 -> 저장됨)
          INSERT INTO PAY_지급수수료_예외처리_지급공제
		        (지급년월,구분코드,사원코드,구분명,과표여부,기지급공제여부,원천세공제여부,보험사코드,항목코드,지급공제항목,지급공제액,등록자,등록일자)
          SELECT 지급년월
		        ,@항목구분 AS 구분코드
				,사원코드
				,@구분명

				,(CASE WHEN @항목구분 = '10001' THEN 'N' ELSE 'Y' END) AS 과표여부  --기타공제인 경우 과표여부(N)
    	        ,'Y' AS 기지급공제여부
		        ,'N' AS 원천세공제여부 --사용하지 않음(기본값 : N)
				,@보험사코드

				,항목코드
				,수당항목명 AS 지급공제항목
				,금액
				,@등록사원코드
				,GETDATE() 
		    FROM #tmp_항목관리 A
		   WHERE ISNULL(금액,0) <> 0
		   /*
		     AND NOT EXISTS( SELECT 'X' 
			                  FROM PAY_지급수수료_예외처리_지급공제
			                  WHERE 지급년월 = A.지급년월 AND 구분코드 = @항목구분 AND 항목코드 = A.항목코드 AND 사원코드 = A.사원코드)
           */
          --------------------------------------------------------------------------------------------------//끝   

