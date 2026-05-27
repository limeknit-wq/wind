-- select * from 보험사별_수입수수료유지율V
-- 신전산 MegaNet 반영 완료 

CREATE VIEW [dbo].[보험사별_수입수수료유지율V]
AS

   SELECT AA.업적년월,
          AA.보험사코드, 		  
          ISNULL(AA.지점코드,'') AS 원장_지점코드, 
		  ISNULL(AA.지점명,'')   AS 원장_지점명, 
		  AA.증권번호, 
		  AA.사용인코드, 
		  AA.사용인명, 
          AA.모집액, 
		  AA.유지액,		  
		  (CASE WHEN AA.모집액 = 0 THEN '0' ELSE CONVERT(VARCHAR(8),CONVERT(VARCHAR, (AA.유지액 /AA.모집액) * 100)) END) AS 유지율,		  
		  AA.수기_사업단,
		  AA.수기_지사,
		  AA.수기_지점,
		  ISNULL(LEFT(REPLACE(REPLACE(AA.계약일자,'-',''),'/',''),8),'') AS 계약일자,
		  ISNULL(AA.보험료,0) AS 보험료,

		  BB.NM_CODE AS 보험사명,
		  CASE WHEN BB.STR_RELATION2 = 'L' THEN '생보'
			   WHEN BB.STR_RELATION2 = 'N' THEN '손보'
			   ELSE ''
		  END AS 보험사구분

		  -- 사원사용인정보 테이블에 중복 자료가 존재함으로 해당 VIEW에서는 제외함.(※ 2017.02.06 백성흠 작업)
          --ISNULL(DD.사원코드,'') AS 사원코드,
	      --ISNULL(DD.사원명,'')   AS 사원명,
	      --ISNULL(DD.본부코드,'') AS 본부코드,
	      --ISNULL(DD.본부명,'')   AS 본부명,
	      --ISNULL(DD.지사코드,'') AS 지사코드,
	      --ISNULL(DD.지사명,'')   AS 지사명,
	      --ISNULL(DD.지점코드,'') AS 지점코드,
	      --ISNULL(DD.지점명,'')   AS 지점명,
	      --ISNULL(DD.팀코드,'')   AS 팀코드,
	      --ISNULL(DD.팀명,'')     AS 팀명
     FROM (
	        --1.교보생명(ISR101	교보생명)
           SELECT 업적년월, 
		          'ISR101' AS 보험사코드,
		          지점코드, 
				  지점명, 
				  증권번호,
		          사원코드              AS 사용인코드, 
				  사원명                AS 사용인명, 
				  [25회차통산유지_성립] AS 모집액, 
				  [25회차통산유지_유지] AS 유지액,
				  사업단                AS 수기_사업단,
				  ''                    AS 수기_지사,
				  ''                    AS 수기_지점,
				  계약일자,
				  보험료
             FROM RAW2_교보생명_유지율 (NOLOCK)
           
		   UNION ALL
	        --2.동부생명(ISR102	동부생명)
           SELECT 업적년월, 
		          'ISR102'     AS 보험사코드,
		          ''          AS 지점코드, 
				  ''          AS 지점명, 
				  증권번호,
		          사용인코드  AS 사용인코드, 
				  ''          AS 사용인명, 
				  모집환산P   AS 모집액, 
				  유지환산P   AS 유지액,
				  사업단      AS 수기_사업단,
				  지사        AS 수기_지사,
				  지점        AS 수기_지점,
				  계약일자,
				  보험료
             FROM RAW2_DB생명_유지율 (NOLOCK)  --구.동부생명(00003)
           
		   UNION ALL
	        --3.동양생명(ISR103	동양생명)
           SELECT 업적년월, 
		          'ISR103'     AS 보험사코드,
		          ''          AS 지점코드, 
				  ''          AS 지점명, 
				  증권번호,
		          모집인사번  AS 사용인코드, 
				  모집인명    AS 사용인명, 
				  모집고      AS 모집액, 
				  유지고      AS 유지액,
				  사업단      AS 수기_사업단,
				  ''          AS 수기_지사,
				  ''          AS 수기_지점,
				  계약일자,
				  보험료
             FROM RAW2_동양생명_유지율 (NOLOCK)
           
		   UNION ALL
	        --4.라이나생명(ISR114	라이나생명)
           SELECT 업적년월, 
		          'ISR114'     AS 보험사코드,
		          ''          AS 지점코드, 
				  ''          AS 지점명, 
				  증권번호,
		          수금인코드  AS 사용인코드, 
				  수금인명    AS 사용인명, 
				  신계약ANP   AS 모집액, 
				  유지ANP     AS 유지액,
				  사업단      AS 수기_사업단,
				  ''          AS 수기_지사,
				  ''          AS 수기_지점,
				  (CASE WHEN LEN(ISNULL(LEFT(REPLACE(REPLACE(계약일자,'-',''),'/',''),8),'')) = 7
				        THEN '20'+RIGHT(ISNULL(LEFT(REPLACE(REPLACE(계약일자,'-',''),'/',''),8),''),6)
						ELSE 계약일자
				        END) AS 계약일자,   --EX. 계약일자 : 2161031 -> 20161031 
				  보험료
             FROM RAW2_라이나생명_유지율 (NOLOCK)
           
		   UNION ALL
	        --5.메트라이프(ISR112	메트라이프)
           SELECT 업적년월, 
		          'ISR112'     AS 보험사코드,
		          ''          AS 지점코드, 
				  ''          AS 지점명, 
				  증권번호,
		          모집자코드  AS 사용인코드, 
				  모집자      AS 사용인명, 
				  모집SC      AS 모집액, 
				  유지SC      AS 유지액,
				  사업단      AS 수기_사업단,
				  ''          AS 수기_지사,
				  ''          AS 수기_지점,
				  계약일자,
				  보험료
             FROM RAW2_메트라이프_유지율 (NOLOCK)
           
		   UNION ALL
	        --6.미래에셋생명(ISR106	미래에셋생명)
           SELECT 업적년월, 
		          'ISR106'       AS 보험사코드,
		          ''            AS 지점코드, 
				  ''            AS 지점명, 
				  증서번호      AS 증권번호,
		          구성원코드    AS 사용인코드, 
				  구성원명      AS 사용인명, 
				  모집효율성적  AS 모집액, 
				  유지효율성적  AS 유지액,
				  사업단        AS 수기_사업단,
				  ''            AS 수기_지사,
				  ''            AS 수기_지점,
				  계약일자,
				  보험료
             FROM RAW2_미래에셋생명_유지율 (NOLOCK)
           
		   UNION ALL
	        --7.삼성생명(ISR108	삼성생명)
           SELECT 업적년월, 
		          'ISR108'       AS 보험사코드,
		          지점코드, 
				  지점명, 
				  증권번호,
		          사원코드        AS 사용인코드, 
				  사원명          AS 사용인명, 
				  (모집고 * 1000) AS 모집액, 
				  (유지고 * 1000) AS 유지액,
				  사업단          AS 수기_사업단,
				  ''              AS 수기_지사,
				  ''              AS 수기_지점,
				  계약일자,
				  보험료
             FROM RAW2_삼성생명_유지율 (NOLOCK)
           
		   UNION ALL
	        --8.신한생명(ISR111	신한생명)
           SELECT 업적년월, 
		          'ISR111'         AS 보험사코드,
		          ''              AS 지점코드, 
				  ''              AS 지점명, 
				  보험계약번호    AS 증권번호,
		          모집자인사번호  AS 사용인코드, 
				  모집자인사명    AS 사용인명, 
				  모집고          AS 모집액, 
				  유지고          AS 유지액,
				  사업단          AS 수기_사업단,
				  ''              AS 수기_지사,
				  ''              AS 수기_지점,
				  계약일자,
				  보험료
             FROM RAW2_신한생명_유지율 (NOLOCK)
           
		   UNION ALL
	        --9.ABL생명(ISR110	구.알리안츠생명)
           SELECT 업적년월, 
		          'ISR110'             AS 보험사코드,
		          지점코드, 	      
				  지점명, 		       
				  증권번호,		      
		          사원코드            AS 사용인코드, 
				  사원명              AS 사용인명, 
				  [25회합산_모집ANP]  AS 모집액, 
				  [25회합산_유지ANP]  AS 유지액,
				  사업단              AS 수기_사업단,
				  ''                  AS 수기_지사,
				  ''                  AS 수기_지점,
				  계약일자,
				  보험료
             FROM RAW2_ABL생명_유지율 (NOLOCK) 
           
		   UNION ALL
	        --10.처브라이프생명(ISR120	처브라이프생명)
           SELECT 업적년월, 
		          'ISR120'         AS 보험사코드,
		          ''              AS 지점코드, 	  
				  ''              AS 지점명, 		   
				  증권번호,		  
		          AGENT코드       AS 사용인코드, 
				  AGENT명         AS 사용인명, 
				  모집ANP         AS 모집액, 
				  유지ANP         AS 유지액,
				  사업단          AS 수기_사업단,
				  ''              AS 수기_지사,
				  ''              AS 수기_지점,
				  계약일자,
				  보험료
             FROM RAW2_처브라이프생명_유지율 (NOLOCK) 
           
		   UNION ALL
	        --11.한화생명(ISR107	한화생명)
           SELECT 업적년월, 
		          'ISR107'         AS 보험사코드,
		          ''              AS 지점코드, 	  
				  ''              AS 지점명, 		   
				  증권번호,		  
		          모집인코드      AS 사용인코드, 
				  모집인명        AS 사용인명, 
				  모집CMIP        AS 모집액, 
				  유지CMIP        AS 유지액,
				  사업단          AS 수기_사업단,
				  ''              AS 수기_지사,
				  ''              AS 수기_지점,
				  계약일자,
				  보험료
             FROM RAW2_한화생명_유지율 (NOLOCK) 
           
		   UNION ALL
	        --12.현대라이프(ISR116	현대라이프)
           SELECT 업적년월, 
		          'ISR116'         AS 보험사코드,
		          지점코드, 	  
				  지점명, 		   
				  증권번호,		  
		          사원코드        AS 사용인코드, 
				  사원명          AS 사용인명, 
				  (모집고 * 1000) AS 모집액, 
				  (유지고 * 1000) AS 유지액,
				  사업단          AS 수기_사업단,
				  ''              AS 수기_지사,
				  ''              AS 수기_지점,
				  계약일자,
				  보험료
             FROM RAW2_현대라이프_유지율 (NOLOCK) 
           
		   UNION ALL
	        --13.흥국생명(ISR104	흥국생명)
           SELECT 업적년월, 
		          'ISR104'         AS 보험사코드,
		          ''              AS 지점코드, 	  
				  ''              AS 지점명, 		   
				  계약번호        AS 증권번호,		  
		          모집설계사코드  AS 사용인코드, 
				  모집설계사명    AS 사용인명, 
				  모집고          AS 모집액, 
				  유지고          AS 유지액,
				  사업단          AS 수기_사업단,
				  ''              AS 수기_지사,
				  ''              AS 수기_지점,
				  계약일자,
				  보험료
             FROM RAW2_흥국생명_유지율 (NOLOCK) 
           
		   UNION ALL
	        --14.ING생명(ISR118	오렌지라이프)  (구.(ING생명) : 2018.09.07 백성흠)
           SELECT 업적년월, 
		          'ISR118'         AS 보험사코드,
		          ''              AS 지점코드, 	  
				  ''              AS 지점명, 		   
				  증권번호,		  
		          수금FC번호      AS 사용인코드, 
				  수금FC명        AS 사용인명, 
				  모집CMIP        AS 모집액, 
				  유지CMIP        AS 유지액,
				  사업단          AS 수기_사업단,
				  ''              AS 수기_지사,
				  ''              AS 수기_지점,
				  계약일자,
				  보험료				 
             FROM RAW2_오렌지라이프_유지율 (NOLOCK) 
           
		   UNION ALL
	        --15.KB생명(ISR119	KB생명)
           SELECT 업적년월, 
		          'ISR119'         AS 보험사코드,
		          ''              AS 지점코드, 	  
				  ''              AS 지점명, 		   
				  증권번호,		  
		          모집설계사코드  AS 사용인코드, 
				  모집설계사명    AS 사용인명, 
				  모집성적FC      AS 모집액, 
				  유지성적FC      AS 유지액,
				  사업단          AS 수기_사업단,
				  ''              AS 수기_지사,
				  ''              AS 수기_지점,
				  계약일자,
				  보험료
             FROM RAW2_KB생명_유지율 (NOLOCK) 
           
		   UNION ALL
	        --16.KDB생명(ISR105	KDB생명)
           SELECT 업적년월, 
		          'ISR105'               AS 보험사코드,
		          ''                    AS 지점코드, 	  
				  ''                    AS 지점명, 		   
				  계약번호              AS 증권번호,		  
		          모집자설계사          AS 사용인코드, 
				  모집자설계사명        AS 사용인명, 
				  모집1차년도환산월초   AS 모집액, 
				  유지1차년도환산월초   AS 유지액,
				  사업단                AS 수기_사업단,
				  ''                    AS 수기_지사,
				  ''                    AS 수기_지점,
				  계약일자,
				  보험료
             FROM RAW2_KDB생명_유지율 (NOLOCK) 
			 
		   UNION ALL
	        --17.NH생명(ISR116	NH생명)
           SELECT 업적년월, 
		          'ISR116'            AS 보험사코드,
		          ''                 AS 지점코드, 
				  ''                 AS 지점명, 
				  증권번호,
		          모집설계사개인번호 AS 사용인코드, 
				  모집설계사성명     AS 사용인명, 
				  모집금액           AS 모집액, 
				  유지금액           AS 유지액,
				  사업단             AS 수기_사업단,
				  ''                 AS 수기_지사,
				  ''                 AS 수기_지점,
				  계약일자,
				  보험료
             FROM RAW2_NH생명_유지율 (NOLOCK)
			            
		   UNION ALL
	        --18.PCA생명(ISR115	PCA생명)
           SELECT 업적년월, 
		          'ISR115'               AS 보험사코드,
		          ''                    AS 지점코드, 	  
				  ''                    AS 지점명, 		   
				  증권번호,		  
		          수금코드              AS 사용인코드, 
				  수금인                AS 사용인명, 
				  BM모집AFYC            AS 모집액, 
				  유지AFYC              AS 유지액,
				  사업단                AS 수기_사업단,
				  ''                    AS 수기_지사,
				  ''                    AS 수기_지점,
				  계약일자,
				  보험료
             FROM RAW2_PCA생명_유지율 (NOLOCK) 
          ) AA
		  LEFT OUTER JOIN SY_HRCODE     BB (NOLOCK) ON AA.보험사코드 = BB.CD_CODE AND BB.CL_CODE = 'IS01'
          --LEFT OUTER JOIN 사원사용인정보 CC (NOLOCK) ON AA.보험사코드 = CC.보험사코드 AND AA.사용인코드 = CC.등록코드 AND ISNULL(CC.등록코드,'') <> ''
          --LEFT OUTER JOIN 사원마스터V    DD (NOLOCK) ON CC.사원코드 = DD.사원코드
		  






