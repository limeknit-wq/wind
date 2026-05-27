
 
-- =============================================
-- Author:		 
-- Edite date: 2020.02.27
-- Description:	계약_수금마스터  => 계약에서, 수금업로드 테이블로 일괄이관...
 

-- select * from 계약_수금업로드 where 작업일자 like '201603%'
-- delete from 계약_수금업로드 where 작업일자 like '201603%'
-- P_ContractUpload_계약수금_수금업로드이관 'i',7567,'20200420','ISR106','admin'
-- =============================================
CREATE PROCEDURE [dbo].[P_ContractUpload_계약수금_수금업로드이관](
 
	 @구분					VARCHAR(10)		= 'i'
	,@수금번호              int = 0 
	,@수금반영일자			VARCHAR(8)		= ''
	,@보험사코드			VARCHAR(15)		= ''
	,@등록사원코드			VARCHAR(50)		= ''
	
	 
) 


AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	declare 
	  @납입회차숫자 int   
	    

	--삼성생명 : 청약철회 건은 종납회차 = 0 이므로 -> 납입회차 = 1 처리함
	--IF (@보험사코드 = 'ISR108' AND @납입회차 = 0) SET @납입회차 = 1;
	
	
   -- 1. 대량작업로그생성작업 ==> 시작시...
	declare   @A_프로시져명 varchar(200) = object_name(@@procid)
	        , @Rtn_일련번호 bigint   -- 시작시 생성 일련번호
	        , @tmp_일련번호 bigint   -- 종료시,,, 임시.
			, @A_작업사원 varchar(10) = @등록사원코드
			, @A_작업명   varchar(200) = '계약업로드시 수금업로드에 동시반영 ==> 작업일자='+@수금반영일자+' 보험사코드='+@보험사코드 

    exec P_SY_대량작업이력생성 'i', @A_프로시져명 , @A_작업명, @A_작업사원, 0,'보유수금', @Rtn_일련번호 output   
	 

	  -- 해당건 먼저 삭제후 처리...
	  -- 보유계약 동시 반영일때는 삭제하지 않는다....
     /*
		DELETE	A
		FROM	계약_수금업로드 AS A
		WHERE	수금반영일자 = @수금반영일자 
		AND		보험사코드   = @보험사코드 
	 */
	
	-- 보유계약 업로드 한자료를 가져온다.
    select 작업일자, 보험사코드, 증권번호, 모집인사용인코드, 모집인사원코드, 수금인사용인코드,수금인사원코드,
	       case when 보험사코드='ISR108' and isnull(납입회차,0)=0 then 1 else isnull(납입회차,0) end as 납입회차, 
		   isnull(최종납입월도,'') as 최종납입월도,
		   isnull(최종납입일자,'') as 최종납입일자, 계약상태_원수사, 
		   isnull(계약일자,'') as 계약일자, 계약자명, 주피보험자, 상품명,
		   isnull(보험료,0) as 보험료, isnull(실보험료,0) as 입금보험료,
		   납입방법, 이체일
	 into #tmp_수금업로드
	 from 계약_장기보유계약업로드(nolock) a	   
	 where 작업일자   = @수금반영일자  --'20200220' 
	   and 보험사코드 = @보험사코드    -- 'ISR213'
	   -- 수금_업로드에 반영안된것만 가져오기.
	   and not exists(select 'x' from 계약_수금업로드 where 수금반영일자 = @수금반영일자 and 보험사코드 = @보험사코드 and 증권번호 = a.증권번호 )

--///////////////  보험사별 처리 옵션 ///////////////////////
  

	--  1.보험료 = 0  인것은 수금반영안한다.
	delete	-- select * 
	from #tmp_수금업로드 
    where (보험사코드 in ('ISR101','ISR102','ISR103','ISR114','ISR117','ISR104', 'ISR122','ISR119','ISR205','ISR201') and 보험료 = 0)
	     
	-- 2.최종납입월도, 납입회차 체크
	delete
	from #tmp_수금업로드 
    where (보험사코드 in ('ISR103') and (최종납입월도 ='' and 납입회차=''))
	 
	-- 3. 라이나개별 처리 ,ISR114
	delete -- select *
	from #tmp_수금업로드 
    where (보험사코드 in ('ISR114') and (최종납입월도 ='000000' or  납입회차='0' or 최종납입일자 ='00000000'))
	 
	-- 4. 수금사용인,증번 
	update a set  수금인사용인코드 = replace(left(수금인사용인코드,3),'0','') + substring(수금인사용인코드,4,len(수금인사용인코드)) 
	from #tmp_수금업로드 a
    where 보험사코드 in ('ISR112','ISR108','ISR110','ISR107','ISR105')  -- 매트라이프, 삼성생명, abl생명,한화생명,KDB생명

	-- 5.증권번호 
	update a set  증권번호 = convert(bigint,증권번호) 
	from #tmp_수금업로드 a
    where 보험사코드 in ('ISR112','ISR108','ISR104','ISR105', 'ISR116', 'ISR115' )  -- 매트라이프, 삼성생명, 흥국생명,KDB생명, NH생명,PCA 생명
	
	-- 6.ABL생명 처리
	delete -- select *
	from #tmp_수금업로드 
    where (보험사코드 in ('ISR110') and ( 납입회차='0' and 최종납입일자 =''))
	 
	-- 7.한화생명 처리
	delete -- select *
	from #tmp_수금업로드 
    where (보험사코드 in ('ISR107') and ( (최종납입일자 ='00000000' or 최종납입일자 ='') and 납입회차 = '0'))
	 

	-- 8.라이나생명 증번처리..
	update a
	  set  증권번호 =convert(varchar(30),convert(bigint,증권번호)) -- 숫자민 있는 경우
	 from #tmp_수금업로드 a
    where 보험사코드 = 'ISR114' and 증권번호 not like '%[A-z]%'
 
	-- 9.AIA 생명
	 update a 
	    set 납입회차 = case when 계약일자 >= 최종납입월도 then '1' else  datediff(month, 계약일자, 최종납입월도+'01') +1  end
	 from #tmp_수금업로드 a
    where 보험사코드 = 'ISR114' and isnull(납입회차,'') = ''
	 

	-- 9.NH생명
	delete a  -- select *
	from #tmp_수금업로드 a
    where 보험사코드 = 'ISR116' and ( (보험료=0 and 납입회차 ='0') or ((최종납입일자 = '') or (최종납입월도 = '')))
	 

	-- 10. 푸르덴셜생명  ----------------------------------------------------------------------------------------------------
	 
	  delete a from #tmp_수금업로드 a
	    where 보험사코드 ='IRS121' and 최종납입월도 ='' and (len(계약일자) < 8 and len(최종납입일자) < 8 ) 
	   
	  update a set 계약일자 = convert(char(6),dateadd(mm,(convert(int,납입회차)-1)*(-1),replace(최종납입일자,'-','')),112)+'01'
	  from #tmp_수금업로드 a
	    where 보험사코드 ='IRS121' and 최종납입월도 ='' and (계약일자 = '' and 최종납입일자 <> '')
	 
	  update a 
	    set  최종납입월도 = left(convert(varchar(8),dateadd(m,convert(int,납입회차)-1,계약일자),112),6)
	  from #tmp_수금업로드 a
	    where 보험사코드 ='IRS121' and 최종납입월도 ='' 
    ---------------------------------------------------------------------------------------------------------------------------

 --######### 2. 손보사 처리 ###################################################################################################################3

 -- DB손보, 최종납입일자 = '' 면 return,  최종월도 없음... -------------------------------------------------------------------

   update a   
      set 증권번호 = case when charindex('-',증권번호) > 0 then substring(증권번호,1, charindex('-',증권번호) -1)  else 증권번호 end
    from #tmp_수금업로드 a
	    where 보험사코드= 'ISR202'

   delete a
     from #tmp_수금업로드 a
	    where 보험사코드= 'ISR202' and isnull(최종납입월도,'')  = '' and (len(계약일자) < 8 and len(최종납입일자) < 8 )

   update a 
	  set 최종납입월도 =  left(convert(varchar(8),dateadd(m,convert(int,납입회차)-1,(convert(char(6),dateadd(mm,(convert(int,납입회차)-1)*(-1),replace(최종납입일자,'-','')),112)+'01' )),112),6)
     from #tmp_수금업로드 a
	    where 보험사코드= 'ISR202' and isnull(최종납입월도,'')  = '' and (isnull(계약일자,'') = '' and isnull(최종납입일자,'') <> '')
  
  -- 롯데손보. -------------------------------------------------------------------
       delete a
       from #tmp_수금업로드 a
	    where 보험사코드 in ('ISR209','ISR202') and (보험료 =0 or 최종납입일자 = '')
	
       update a 
	     set 증권번호 = left(증권번호,16) -- 2019.05.24 손혜진 수정 : 백지수 과장요청 15자리에서 16자리로 변경됨
       from #tmp_수금업로드 a
	    where 보험사코드 ='ISR209'  
 

	-- 한화손보 -----------------------------------
	delete a
	from #tmp_수금업로드 a
	    where 보험사코드 in ('ISR206','ISR207','ISR208') and 최종납입일자 = ''
  
    update a
	    set  수금인사용인코드 = substring(수금인사용인코드,CHARINDEX('/',수금인사용인코드)+1,len(수금인사용인코드)-CHARINDEX('/',수금인사용인코드))	  
	from #tmp_수금업로드 a
	    where 보험사코드 ='ISR206' 
		 

	-- 흥국화재 ------------------------
	delete a
	from #tmp_수금업로드 a
	    where 보험사코드 ='ISR206' 
		  and (최종납입일자 in ('00000101','00010101'))
	  

	-- MG손보 -------------------------------------------------------------
    update a set 증권번호 = replace(증권번호,'-','') 
	from #tmp_수금업로드 a
	    where 보험사코드 ='ISR203' 
		  
	 ---- ////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
	  
  

        --  if not Exists(select 'x' from 계약_수금업로드(nolock) 
		--       where 보험사코드=@보험사코드 and 증권번호 =@증권번호 and 납입회차 = @납입회차숫자 and 최종월도 = @최종월도) 
		--  begin 
			-- 업로드 테이블에 INSERT
	 	INSERT INTO 계약_수금업로드(
				수금번호, 수금반영일자, 보험사코드, 증권번호, 납입회차 
				,모집인사용인, 수금인사용인, 보험료, 입금보험료 
				,계약일자, 소멸일자, 상품명, 계약자명, 주피보험자명
				,최종월도, 최종입금일, 이체일자, 수금방법, 납입방법,  원수사계약상태
				,등록사원코드, 수정사원코드)

	      select @수금번호, 작업일자 as 수금반영일자, 보험사코드, 증권번호, 납입회차 
				,isnull(모집인사용인코드, 수금인사용인코드) as 모집인사용인
				,isnull(수금인사용인코드, 모집인사용인코드) as 수금인사용인
				, 보험료, 입금보험료 
				,계약일자, '' 소멸일자, 상품명, 계약자명, 주피보험자
				,최종납입월도, 최종납입일자, 이체일, '' 수금방법, 납입방법,  계약상태_원수사
				,@등록사원코드, @등록사원코드
           from  #tmp_수금업로드 a
		   where not exists( select 'x' from 계약_수금업로드(nolock)
		                      where 보험사코드 = a.보험사코드 and 증권번호 = a.증권번호 and 납입회차 = a.납입회차 )
	   


	-- 2.대량작업로그생성작업 ==> 종료시..
	exec P_SY_대량작업이력생성 'e', @A_프로시져명 , @A_작업명, @A_작업사원, @Rtn_일련번호,'보유수금', @tmp_일련번호 output  
 



	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END  