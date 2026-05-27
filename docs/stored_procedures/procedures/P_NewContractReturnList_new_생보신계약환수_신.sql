

-- 1. 생보신계약 환수 추출 ///////////////////////////////////

-- =============================================
-- Author:		S.H.J
-- Create date: 2017.01.05
-- Description:	생보신계약환수2

-- EXEC [P_NewContractReturnList_new_생보신계약환수_신] '1','i','0000000001','201611' 
-- =============================================
CREATE PROCEDURE [dbo].[P_NewContractReturnList_new_생보신계약환수_신]
  @TABINDEX		AS VARCHAR(1)  = ''
, @GBN          as varchar(1)  = 'i'  -- i:신규생성, s:조회
, @점포코드		AS VARCHAR(10) = ''
, @업적년월		AS VARCHAR(6)  = ''
, @보험사코드	AS VARCHAR(10) = ''
, @증권번호		AS VARCHAR(20) = ''
, @계약자명		AS VARCHAR(50) = ''
, @시작일자		AS VARCHAR(8)  = ''
, @종료일자		AS VARCHAR(8)  = ''
, @작업사원코드 as varchar(10)='ADMIN'

AS
BEGIN
	 
	SET NOCOUNT ON;

   IF @TABINDEX = '0'
   BEGIN

		 if @GBN = 'i' begin  -- 증번건별에서 자료생성..

				-- 신계약
				-- 조건: 업적월, 중복증번, 회차 수수료합계 +- "0"제외,  생보만

				 select a.업적년월, a.보험사코드,b.보험사명,a.증권번호, a.본부 ,a.본부명,a.지사,a.지사명,a.지점,a.지점명,
						a.FP코드,a.사원명,b.모집사원코드,b.모집사용인코드, b.모집_사원명 모집사원명, dbo.UFN_GET_NMCODE('IS139', a.계약구분정보) as 계약상태,a.계약상세정보,
						a.계약일자,a.계약자명,a.피보험자명,a.상품명,a.납입방법 ,a.보험료,b.월납P,a.환산성적,a.보종코드,
						a.모집유지수수료,a.성과수수료,a.기타수수료,a.수수료합계,a.비고,a.납입회차, 0 처리구분
					into #tmp_생보신계약환수_신계약  -- drop table #tmp_생보신계약환수_신계약
					from Pay_증권번호별수수료V a
					left outer join 계약마스터v b on a.보험사코드 = b.보험사코드 and a.증권번호 = b.증권번호  
				  where a.업적년월 = @업적년월
					and a.보험사코드 like 'ISR1%' -- 신계약은 생보만...
	         
				 --  업적월, 중복증번, 회차 수수료합계 +- "0"제외,
				  select 보험사코드,증권번호,count(*) 건수,sum(수수료합계) 보험료
					into #tmp_제외건  -- drop table #tmp_제외건
				   from #tmp_생보신계약환수_신계약 
				  group by 보험사코드,증권번호 
				  having (count(*) > 1 and sum(수수료합계) = 0)

				   update a set 처리구분=1
					 from #tmp_생보신계약환수_신계약  a
					 inner join #tmp_제외건 b on a.보험사코드 = b.보험사코드 and a.증권번호 = b.증권번호 


				  -- 기자료 삭제
				   delete Pay_생보신계약환수_신계약 where 업적년월 = @업적년월

				  -- 신규등록
				   insert into Pay_생보신계약환수_신계약(
					   업적년월, 보험사코드, 증권번호, 본부, 본부코드, 지사, 지사명, 지점, 지점명, 사원코드
					 , 사원명, 모집사원코드,모집사용인코드,모집사원명,계약일자, 계약자, 피보험자, 계약상태, 계약상세, 상품명, 납입방법, 합계보험료, 월납기준보험료
					 , 환산성적, 보험종목, 모집유지수당, 성과수수료, 기타수수료, 수수료합계, 비고,
					   등록사원코드, 수정사원코드)
				   select 업적년월,보험사코드,증권번호,본부,본부명,지사,지사명,지점,지점명,FP코드 as 사원코드, 
						  사원명,모집사원코드,모집사용인코드,모집사원명,
						  계약일자,계약자명,피보험자명,계약상태, 계약상세정보,상품명,납입방법,보험료,월납P,환산성적,보종코드,
						  모집유지수수료,성과수수료,기타수수료,수수료합계,비고,@작업사원코드,@작업사원코드
					from #tmp_생보신계약환수_신계약 a  
					where a.처리구분 = 0 
					  and a.계약일자 like @업적년월+'%' and a.납입회차 =1 and 수수료합계 > 0

					-- 최종결과
					--select * from Pay_생보신계약환수_신계약 where 업적년월 = @업적년월 ORDER BY 본부 

		end
		else begin  -- 조회시

		      select RD.* from Pay_생보신계약환수_신계약 RD
			       INNER JOIN F_ORG_TopDown(@점포코드) BR ON RD.지점 = BR.점포코드
				WHERE	RD.업적년월 = @업적년월
		         AND	RD.증권번호 LIKE @증권번호 + '%' 
                 and    RD.보험사코드 like @보험사코드 + '%' 

		         AND	ISNULL(RD.계약자, '') LIKE @계약자명 + '%'

				AND		(CASE WHEN @시작일자 = '' OR @시작일자 = '%' THEN '1' ELSE RD.계약일자 END ) 
					>=	(CASE WHEN @시작일자 = '' OR @시작일자 = '%' THEN '1' ELSE @시작일자 END ) 

				AND		(CASE WHEN @종료일자 = '' OR @종료일자 = '%' THEN '1' ELSE RD.계약일자 END ) 
					<=	(CASE WHEN @종료일자 = '' OR @종료일자 = '%' THEN '1' ELSE @종료일자 END ) 
				-- 2017.03.13
				AND	 CASE WHEN @보험사코드 = 'ISR114' THEN LEFT(RD.증권번호,5) ELSE '1' END
				<>
					CASE WHEN @보험사코드 = 'ISR114' THEN '11398' ELSE '0' END

				ORDER BY BR.순서3
		 
		end
    END  -- end of TabIndex=0

	ELSE BEGIN  -- 생보신계약환수 (환수부활)화면

	   if @GBN = 'i' begin
	       /*
	         조건: 업적월, 중복증번 수수료합계 +- "0"제외	생손보전체(일반제외)	
                  : 일반수수료발생건 제외(손보)	
                 증번만 집계해서, 수수료합=0 제외, 부활/환수건 다 가져온다	

             	환수 = 수수료(-)
	            부활 = 환수사유가 부활로 되어 있는거 가져와서
            */
 

 /*
	조건수정	[2017.1.18]					
	중복건			                    단일건		
1	수수료합계<0			            수수료합계<0		
	단,계약일자=업적월 증번삭제			단,계약일자=업적월 증번삭제		

2	계약상태: 부활			            계약상태:부활		
	단,계약일자=업적월 증번삭제			단,계약일자=업적월 증번삭제		
	※ 계약상태:일반/화재 제외

 -- 환수건
	1.증번 중복건
	2. 수수료합계 < 0 
	=> 계약일자 = 업적월 => 삭제

 -- 계약상태 : 부활
    1. 중복건 다 가져온다
	2. 계약일 = 업적월  => 삭제

*/

				 select a.업적년월, a.보험사코드,b.보험사명,a.증권번호, a.본부,a.본부명,a.지사,a.지사명,a.지점,a.지점명,
						a.FP코드,a.사원명, b.관리사원코드,b.관리_사원명,'' 관리사용인코드,
						a.계약일자,a.계약자명,a.피보험자명,a.상품명,a.납입방법 ,a.보험료,b.월납P,a.환산성적,a.보종코드,

						b.최종납입월도,a.납입회차 최종납입회차, 
						a.환수성적,a.부활성적,	
						dbo.UFN_GET_NMCODE('IS74', a.계약구분정보) as 환수사유,a.계약상세정보 as 환수사유상세,

						a.모집유지수수료,a.성과수수료,a.기타수수료,a.환수수수료,a.수수료합계,a.비고 , 0 처리구분 
				  into #tmp_생보환수부활 -- drop table #tmp_생보환수부활
				  from Pay_증권번호별수수료V a(nolock)  
					left outer join 계약마스터v b on a.보험사코드 = b.보험사코드 and a.증권번호 = b.증권번호  
				  where a.업적년월 =   @업적년월
					 and a.보종코드 not in ('일반')  
  
                  -- 중복건처리용
				 -- select * into #tmp_생보환수부활 from #tmp_생보환수부활_원본
				  -- 단일처리용
                  select * into #tmp_생보_부활_단일건  -- drop table #tmp_생보부활_단일건
				     from #tmp_생보환수부활 -- 단일건 처리요.

           -- 1.환수건처리
                 --// 중복증권번호건, 합계수수료 < 0    /////////////////////////////////////////////////////////////////////////////////////// 
				  select 보험사코드,증권번호,count(*) 건수,sum(수수료합계) 수수료합계 , '000000' 계약일자
					 into #tmp_중복건   -- drop table #tmp_중복건
				   from #tmp_생보환수부활
				  --where 환수사유 not in ('부활','환수') 
				   group by 보험사코드,증권번호 having count(*) > 1 -- and sum(수수료합계) < 0

    	           -- 우선, 단일건에서 중복건 제외   
                    --   delete a from #tmp_생보환수부활_단일건 a
					--      inner join #tmp_중복건 b on a.보험사코드 = b.보험사코드 and a.증권번호 = b.증권번호 
				   -- 계약일자 업데이트
	               update a set 계약일자 = left(b.계약일자,6)   from #tmp_중복건 a
				      inner join #tmp_생보환수부활 b on a.보험사코드=b.보험사코드 and a.증권번호 = b.증권번호 

                   delete a from #tmp_생보환수부활 a
				      inner join #tmp_중복건 b on a.보험사코드 = b.보험사코드 and a.증권번호 = b.증권번호 and b.수수료합계 < 0 and b.계약일자 = @업적년월
				  
				   delete from #tmp_생보환수부활 where left(계약일자,6) = @업적년월 and 수수료합계 < 0

				   -- 환수 대상건
				   --select * from #tmp_생보환수부활 where 보험료 < 0
				    
          
		     -- 2.부활건 처리
			 
 -- 계약상태 : 부활
 --   1. 중복건 다 가져온다
 --	2. 계약일 = 업적월  => 삭제

					 select a.업적년월, a.보험사코드,b.보험사명,a.증권번호, a.본부,a.본부명,a.지사,a.지사명,a.지점,a.지점명,
							a.FP코드,a.사원명, b.관리사원코드,b.관리_사원명,'' 관리사용인코드,
							a.계약일자,a.계약자명,a.피보험자명,a.상품명,a.납입방법 ,a.보험료,b.월납P,a.환산성적,a.보종코드,

							b.최종납입월도,b.최종납입회차, 
							a.환수성적,a.부활성적,	
							dbo.UFN_GET_NMCODE('IS74', a.계약구분정보) as 환수사유,a.계약상세정보 as 환수사유상세,

							a.모집유지수수료,a.성과수수료,a.기타수수료,a.환수수수료,a.수수료합계,a.비고 , 0 처리구분 
					  into #tmp_생보_부활  -- drop table #tmp_생보_부활
					  from Pay_증권번호별수수료V a  
						left outer join 계약마스터v b on a.보험사코드 = b.보험사코드 and a.증권번호 = b.증권번호  
					  where a.업적년월 =   @업적년월
						 and a.보종코드 not in ('일반')  

					 	-- 단일건 처리용. 
                        --select * into #tmp_생보_부활_단일건 from #tmp_생보_부활 -- 단일건 처리요.
				  
						 --// 환수 중복증권번호건, 합계수수료 < 0    /////////////////////////////////////////////////////////////////////////////////////// 
						  select 보험사코드,증권번호,count(*) 건수,sum(수수료합계) 보험료 , '000000' 계약일자
							 into #tmp_부활중복건   -- drop table #tmp_부활중복건
						   from #tmp_생보_부활
						   where 환수사유 in ('부활') 
						   group by 보험사코드,증권번호 having count(*) > 1 -- and sum(수수료합계) < 0

						   -- 중복건으로 처리할거 단일건에서 삭제
						   --delete a from #tmp_생보_부활 a
						   --   inner join #tmp_부활중복건 b on a.보험사코드 = b.보험사코드 and a.증권번호 = b.증권번호 

                         -- 계약일자 업데이트
						   update a set 계약일자 = left(b.계약일자,6)   from #tmp_부활중복건 a
							  inner join #tmp_생보_부활 b on a.보험사코드=b.보험사코드 and a.증권번호 = b.증권번호 

							--  select * from #tmp_부활중복건
							delete a from #tmp_생보_부활 a 
						      inner join #tmp_부활중복건 b on a.보험사코드 = b.보험사코드 and a.증권번호 = b.증권번호 and b.계약일자 = @업적년월
						     -- 중복대상건
						    --select * from #tmp_부활중복건 
                       
					        --// 단일처리
						     delete  from #tmp_생보_부활_단일건 where 환수사유 in ('부활') and left(계약일자,6)= @업적년월

                             -- 부활대상건
							-- select * from #tmp_생보_부활_단일건 where 환수사유 in ('부활')


				  delete Pay_생보신계약환수_환수부활 where 업적년월 = @업적년월


				   insert into Pay_생보신계약환수_환수부활(
					  업적년월, 보험사코드, 증권번호, 본부, 본부코드, 지사, 지사명, 지점, 지점명
					, 사원코드, 사원명, 관리사원코드, 관리사용인코드, 관리사원명, 계약일자, 계약자, 상품명, 납입방법, 최종월도
					, 납입회차, 보험료, 보험종목, 환산성적, 환수환산,부활환산, 환수사유, 환수사유상세, 모집유지수당, 성과수수료, 기타수수료
					, 환수수수료, 환수합계, 비고, 등록사원코드, 수정사원코드 
				  )  
				   select 업적년월,보험사코드,증권번호,본부,본부명,지사,지사명,지점,지점명
						 ,FP코드,사원명,관리사원코드,관리사용인코드,관리_사원명 ,계약일자,계약자명,상품명,납입방법,최종납입월도 
						 ,최종납입회차, 보험료,보종코드,환산성적,환수성적,부활성적,환수사유,환수사유상세,모집유지수수료,성과수수료,기타수수료
						 ,환수수수료,수수료합계,비고,@작업사원코드,@작업사원코드
					from #tmp_생보_부활_단일건 where 환수사유 in ('부활')

                    insert into Pay_생보신계약환수_환수부활(
					  업적년월, 보험사코드, 증권번호, 본부, 본부코드, 지사, 지사명, 지점, 지점명
					, 사원코드, 사원명, 관리사원코드, 관리사용인코드, 관리사원명, 계약일자, 계약자, 상품명, 납입방법, 최종월도
					, 납입회차, 보험료, 보험종목, 환산성적, 환수환산,부활환산, 환수사유, 환수사유상세, 모집유지수당, 성과수수료, 기타수수료
					, 환수수수료, 환수합계, 비고, 등록사원코드, 수정사원코드 
				  )  
				   select 업적년월,보험사코드,증권번호,본부,본부명,지사,지사명,지점,지점명
						 ,FP코드,사원명,관리사원코드,관리사용인코드,관리_사원명 ,계약일자,계약자명,상품명,납입방법,최종납입월도 
						 ,최종납입회차, 보험료,보종코드,환산성적,환수성적,부활성적,환수사유,환수사유상세,모집유지수수료,성과수수료,기타수수료
						 ,환수수수료,수수료합계,비고,@작업사원코드,@작업사원코드
					from #tmp_생보환수부활 where 수수료합계 < 0
					 
					
					-- 환수 , 무효해지 => 의 2017.01월부터, 전월까지 수수료합계 누적분 집계  ex) 201701 은 누적없음, 201702 건은 1월분을 누적으로..가져오면됨, 201703 이면, 1~2월까지 누적으로

					   
                 -- 최종결과
				--	select * from Pay_생보신계약환수_환수부활 where 업적년월 = @업적년월 ORDER BY 본부 
	   end
	   else begin

	        select RD.* from Pay_생보신계약환수_환수부활 RD
			       INNER JOIN F_ORG_TopDown(@점포코드) BR ON RD.지점 = BR.점포코드
				WHERE	RD.업적년월 = @업적년월
		         AND	RD.증권번호 LIKE @증권번호 + '%' 
                 and    RD.보험사코드 like @보험사코드 + '%' 

		         AND	ISNULL(RD.계약자, '') LIKE @계약자명 + '%'

				AND		(CASE WHEN @시작일자 = '' OR @시작일자 = '%' THEN '1' ELSE RD.계약일자 END ) 
					>=	(CASE WHEN @시작일자 = '' OR @시작일자 = '%' THEN '1' ELSE @시작일자 END ) 

				AND		(CASE WHEN @종료일자 = '' OR @종료일자 = '%' THEN '1' ELSE RD.계약일자 END ) 
					<=	(CASE WHEN @종료일자 = '' OR @종료일자 = '%' THEN '1' ELSE @종료일자 END ) 

				ORDER BY BR.순서3
	   end

	END
 END

 /*
 -- 신/구 비교 검증자료
  -- 신)환수자료 더 많음.
  select c.NM_CODE,a.증권번호, a.사원코드, a.사원명,a.계약일자, a.상품명,a.납입방법,a.최종월도,a.환수환산,a.부활환산,a.환수사유,a.환수사유상세,a.환수합계
         , d.NM_CODE 구_보험사명, b.CONTACTNO 구_증권번호, b.NO_EMP_M 구_사원코드,b.NM_EMP_M 구_사원명,b.t02_f03 구_계약일자, b.T02_F05 구_상품명,b.T02_F08 구_납입회차, b.T02_F07 구_최종월도
		 , b.T02_F10 구_환산성적, b.T02_F11 구_환수부활환산, b.T02_F12 구_환수사유, b.T02_F15 구_환수합계
    from Pay_생보신계약환수_환수부활 a
      left outer join AC_ROWRECORD_ISR100_TABLE02 b on a.업적년월=b.ACCYYMM and a.보험사코드 = b.ISRCORPCD and a.증권번호 = b.CONTACTNO
	  left outer join SY_HRCODE c on a.보험사코드 = c.CD_CODE and c.CL_CODE='IS01'
	  left outer join SY_HRCODE d on b.ISRCORPCD  = d.CD_CODE and d.CL_CODE='IS01'
  where a.업적년월 ='201611' 
    and b.ISRCORPCD is null
/*
  select c.NM_CODE,a.증권번호, a.사원코드, a.사원명, a.상품명,a.납입방법,a.최종월도,a.환수환산,a.부활환산,a.환수사유,a.환수사유상세,a.환수합계
         , d.NM_CODE 구_보험사명, b.CONTACTNO 구_증권번호, b.NO_EMP_M 구_사원코드,b.NM_EMP_M 구_사원명,b.T02_F05 구_상품명,b.T02_F08 구_납입회차, b.T02_F07 구_최종월도
		 , b.T02_F10 구_환산성적, b.T02_F11 구_환수부활환산, b.T02_F12 구_환수사유, b.T02_F15 구_환수합계
    from AC_ROWRECORD_ISR100_TABLE02 b
      left outer join  Pay_생보신계약환수_환수부활 a on a.업적년월=b.ACCYYMM and a.보험사코드 = b.ISRCORPCD and a.증권번호 = b.CONTACTNO
	  left outer join SY_HRCODE c on a.보험사코드 = c.CD_CODE and c.CL_CODE='IS01'
	  left outer join SY_HRCODE d on b.ISRCORPCD  = d.CD_CODE and d.CL_CODE='IS01'
  where a.업적년월 ='201611' 
    and a.보험사코드 is null
	*/

  -- 구)신계약이 많음 구계약기준으로 신계약에 없는건.
  select d.NM_CODE 구_보험사코드,a.CONTACTNO 구_증권번호,NO_EMP_M 구_사원코드,NM_EMP_M 구_사원명, T01_F03 구_계약일자, T01_F06 구_상품명
         ,T01_F07 구_납입방법, T01_F10 구_환산성적,T01_F17 구_수수료합계
		 ,c.NM_CODE 보험사코드, 증권번호, 사원코드,사원명,계약일자,계약상태, 상품명,납입방법, 환산성적, 수수료합계
    from AC_ROWRECORD_ISR100_TABLE01 a 
      left outer join Pay_생보신계약환수_신계약 b on a.ACCYYMM = b.업적년월 and a.ISRCORPCD = b.보험사코드 and a.CONTACTNO = b.증권번호 
	  left outer join SY_HRCODE c on b.보험사코드 = c.CD_CODE and c.CL_CODE='IS01'
	  left outer join SY_HRCODE d on a.ISRCORPCD  = d.CD_CODE and d.CL_CODE='IS01'
   where a.ACCYYMM = '201611'
    and b.증권번호 is null


  select top 5* from Pay_생보신계약환수_신계약 where 업적년월='201611'  
  select top 5 * from AC_ROWRECORD_ISR100_TABLE01 where accyymm='201611'


  select top 5 * from Pay_생보신계약환수_환수부활
  select top 5 * from AC_ROWRECORD_ISR100_TABLE02 where accyymm='201611'
  */
