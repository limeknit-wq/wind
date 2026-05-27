
/********************************************************************************
* PROCEDURE Name:  [P_사원조직변경]
* author        :  IC,KIM
* version       :  1.0
* Created       :  2016.01.19
* Modify        :  
* Overview      :  사원조직 변경처리...
* INPUT         :  
* USED          :  
* Ex)           :  
* COMMENTS		:
*******************************************************************************/

  --  P_사원조직변경 'P','216726','0000001874','201602','ADMIN'

-- exec P_사원점포변경이력 'P','M218575','0000004724','20210901','admin','사원신규등록'
CREATE procedure [dbo].[P_사원점포변경이력]
	@GBN             varchar(1) = '',  -- 개인한명..처리.
	@사원코드        varchar(10) = '',  -- 사원코드
	@직상점포코드    varchar(10) = '',  -- 상위조직코드	=> 이동할 직상점포코드...
	@조직변경년월    varchar(8) = '',   -- 발령기준년월.. 일자까지...포함.
	@등록사원코드    varchar(10) = '',   -- 변경사원

	@변경사유        varchar(200)=''    -- 2019.03.18 추가.
as
  

declare @ERR_메시지   varchar(500)
declare @DT_TO_CHK varchar(6)

   if NOT EXISTS(select 'x' from 점포마스터 where 점포코드 = @직상점포코드 ) begin
      set @ERR_메시지 = '  등록된 조직이 아닙니다. 조직 확인후 다시 등록하세요 !!  ['+@직상점포코드+']' 
	  Raiserror(@ERR_메시지,16, 1, '', '', '')
	  return 
   end

   if (select LEFT(개설일자,6) from 점포마스터 where 점포코드 = @직상점포코드 ) > LEFT(@조직변경년월,6) 
   begin
      set @ERR_메시지 = '  조직생성일보다 이전날짜로 입력이 될 수 없습니다.  ['+@직상점포코드+']' 
	  Raiserror(@ERR_메시지,16, 1, '', '', '')
	  return 
   end


if (len(@조직변경년월) = 6) set @조직변경년월 = @조직변경년월 +'01'
      

set @DT_TO_CHK = convert(char(8),DATEADD(day,-1,@조직변경년월),112)
set @변경사유 = isnull(@변경사유,'사원개인점포변경')

--if (len(@조직변경년월) = 6) set @조직변경년월 = @조직변경년월 +'01'

declare @회사코드   varchar(10)='',
        @채널       varchar(10)='',
		@본부       varchar(10)='',
		@사업단     varchar(10)='', 
		@지점       varchar(10)='',
		@센터       varchar(10)='',
		@팀         varchar(10)='', 

		@변경전_사업단명 varchar(50), 
		@변경전_본부명   varchar(50),          
		@변경전_지점명   varchar(50),                    
		@변경전_센터명   varchar(50),                    
		@변경전_팀명     varchar(50),     

		@변경전_사업단 varchar(10),
		@변경전_본부   varchar(10),
		@변경전_지점   varchar(10),
		@변경전_센터   varchar(10),
		@변경전_팀     varchar(10),

		@변경후_사업단명 varchar(50),
		@변경후_본부명   varchar(50),          
		@변경후_지점명   varchar(50),                    
		@변경후_센터명   varchar(50),                    
		@변경후_팀명     varchar(50),
		
		@변경일자 varchar(8) = convert(varchar(8), getdate(), 112),
		@사원명   varchar(20),
		
		-- 직책, 직급을 같이감...
		@직책코드   varchar(10),
		@직급코드   varchar(10),
		@직책위임월 varchar(6),

		@nErrMsg	varchar(200)
		     
	if exists(  select	'x'
				from	사원점포변경이력 (nolock)
				where	사원코드 = @사원코드
				and		convert(varchar(8), getdate(), 112) between 시작년월 and 종료년월
				and		시작년월 > @조직변경년월
	)begin
		SET @nErrMsg = '현재 조직보다 이전 날짜로 조직이동이 불가합니다. 사원코드:'+@사원코드;
		RAISERROR(@nErrMsg,16, 1, '', '', '');
		RETURN;
	end		    

if @GBN = 'P'  -- '개인'
begin
	

 select       @회사코드  =isnull(회사코드  ,''),
			  @사업단    =isnull(사업단      ,''),
			  @본부      =isnull(본부      ,''), 
			  @지점      =isnull(지점      ,''),
			  @센터      =isnull(센터        ,''),
			  @팀        =isnull(팀        ,''), 

			  @변경후_사업단명 = 사업단명,
			  @변경후_본부명 = 본부명,
			  @변경후_지점명 = 지점명,                    
			  @변경후_센터명 = 센터명,                    
			  @변경후_팀명   = 팀명       
	     from 점포마스터v 
	    where 점포코드 = @직상점포코드 

   select @변경전_사업단   = 사업단 ,
          @변경전_본부     = 본부 ,
		  @변경전_지점     = 지점 ,
		  @변경전_센터     = 센터 ,
		  @변경전_팀       = 팀 ,
          @변경후_사업단명 = 사업단명,
		  @변경후_본부명   = 본부명,
		  @변경후_지점명   = 지점명,                    
		  @변경후_센터명   = 센터명,                    
		  @변경후_팀명     = 팀명,
		  @사원명          = 사원명       
     from 사원마스터v 
	where 사원코드 = @사원코드 
   /*
	select @직책위임월 = 직책위임월 
	  from 사원점포변경이력 a 
          where a.사원코드 = @사원코드		   
	        and a.일련번호 = ( select max(일련번호) from 사원점포변경이력 b
		                        where b.사원코드 = a.사원코드
							  )
	*/
 -- 맨마직막 조직이 변경하려는 조직과 같을경우..처리..
 if exists ( select 'x' from 사원마스터v a where a.사원코드 = @사원코드 and a.직상점포코드 = @직상점포코드)
	 begin
		 set @ERR_메시지 = '  이미 변경반영된 점포조직입니다. 점포조직 확인후 다시 등록하세요 !! ' 
		  Raiserror(@ERR_메시지,16, 1, '', '', '')
		  return 
	 end
	  

 -- 해당월에 변경건이 있는지 체크...
 if exists ( select 'x' from 사원점포변경이력 a  where a.사원코드 = @사원코드 and a.시작년월 = @조직변경년월  and a.종료년월 = '99991231')	
  begin
   
	 begin Tran
		-- set @ERR_메시지 = '  해당월에 이미 변경된 점포조직이 있습니다.  점포조직 확인후 다시 등록하세요 !! ' 
		--  Raiserror(@ERR_메시지,16, 1, '', '', '')
		--  return 
		   
       -- 변경하려는 조직의 조직시작일자 체크...
		if exists( select 'x' from 점포변경이력 where 점포코드 in (@사업단,@본부,@지점,@센터,@팀) and 시작년월 > left(@조직변경년월,6))
		begin  
		    set @ERR_메시지 = ' 조직변경월('+left(@조직변경년월,6)+') 보다 상위조직중, 조직변경 시작일자가 더 큰조직이 존재합니다.[변경불가] 업무팀에 문의해주세요.!! ' 
		   Raiserror(@ERR_메시지,16, 1, '', '', '')
		   return 
		end  
		   


         -- 해당월거 있으면, 최종자료로 업데이트처리...
		 update a 
		    set 회사코드 = @회사코드 ,
			    채널     = @사업단,
				본부     = @본부, 
				지사     = @지점,
				지점     = @센터,
				팀       = @팀, 
				직상점포코드 = @직상점포코드,
				변경일자 = @변경일자,			-- 2022.02.23 추가
				수정일자 = GETDATE(),			-- 2022.02.23 추가
				수정사원코드 = @등록사원코드,	-- 2022.02.23 추가
				변경사유 = 변경사유+' 동일한 시작일자로 조직 변경' -- 2022.02.23 추가
		   from 사원점포변경이력 a 
          where a.사원코드 = @사원코드	
		    and a.시작년월 = @조직변경년월  
	        and a.종료년월 = '99991231'
			          
	   	-- E: 조직이동 ,  --------------------------------
				   exec	P_SY_사원정보변경이력_등록 
						  'E'                   
						, @변경일자               
						, ''                
						, @사원코드         
						, @사원명
						, @변경전_본부             
						, @변경전_지점             
						, @변경전_센터             
						, @변경전_팀               

						, @변경전_본부명           
						, @변경전_지점명           
						, @변경전_센터명           
						, @변경전_팀명    

						, ''       
						, ''
			         
						, @사원코드         
						, @사원명           

						, @본부             
						, @지점             
						, @센터             
						, @팀               

						, @변경후_본부명           
						, @변경후_지점명           
						, @변경후_센터명           
						, @변경후_팀명          

						, ''         
						, ''         
						,  '조직이동' 
						, @등록사원코드      
                      -------------------------------------------

	  if @@ERROR > 0 begin
		 rollback tran
	  end
	  else begin
		 COMMIT TRAN
			-- 조직이동시 소속지점협회코드 공란처리 201007 이민희과장님과 유선상 협의
			UPDATE	A
			SET		소속지점협회코드 = null
					,수정사원코드 = @등록사원코드
					,수정일자 = getdate()
			FROM	사원마스터 A
			WHERE	사원코드 = @사원코드

		 -- 2020.06.12 손혜진 추가 : 백지수과장 요청 - 조직 이동시 FC로 강등 	
			UPDATE	 A
			SET		 CD_AUTHORITY = '00090'
					,CD_ORG_AUTHORITY = '99'
					,NO_MODIST = @등록사원코드
					,DT_MODIFY = getdate()
			FROM	SY_SYSUSER$$ A
			WHERE	NO_EMP = @사원코드
	  end

 end

 else begin
   begin Tran

  -- /// 조직변경이력 생성
   update a
      set a.종료년월 = convert(char(8),DATEADD(day,-1,@조직변경년월),112)
	  , 수정일자 = getDate()
	  , 수정사원코드 = @등록사원코드
     from 사원점포변경이력 a
    where a.사원코드 = @사원코드
	  and a.종료년월 = '99991231'
   
  -- SELECT * FROM 사원점포변경이력

   insert 사원점포변경이력
          (사원코드, 시작년월,종료년월,변경일자,변경구분,변경사유,회사코드,채널,본부,지사,지점,팀,		   
		   직상점포코드,등록사원코드,등록일자,수정사원코드,수정일자  )
   select @사원코드,
          @조직변경년월,  --CONVERT(NVARCHAR(8), getDate(), 112),
		  '99991231',
		  CONVERT(NVARCHAR(8), getDate(), 112),'00',@변경사유,  
		  회사코드,사업단,본부,지점,센터,팀, @직상점포코드,
		  @등록사원코드,getdate(),--@DT_REGIST,
		  @등록사원코드,getdate() --@DT_MODIFY
	 from 점포마스터v 
	where 점포코드 = @직상점포코드

	

  -- //////////////////////////////////////////////////////////////////////////////////////////////////////////////////
    
  -- 사원마스터에도 현재 조직으로 넣어준다...사원마스터 에는 항상 현재조직..
   /*
      update a set  
	            직상점포   = @직상점포코드,
	            점포코드   = @지점,
			    회사코드   = @회사코드  ,
	            채널       = @채널      ,
			    본부       = @본부      ,
			    사업단     = @사업단    ,
			    지사       = @지사      ,
			    지점       = @지점      ,
			    팀         = @팀        ,
			    점포코드01 = @점포코드01,
			    점포코드02 = @점포코드02,
			    점포코드03 = @점포코드03,
			    점포코드04 = @점포코드04, 
			    최종조직변경일= @조직변경년월
	    from 사원마스터 a
	   where a.사원코드 = @사원코드 
   */

	    	-- E: 조직이동 ,  --------------------------------
				   exec	P_SY_사원정보변경이력_등록 
						  'E'                   
						, @변경일자               
						, ''                
						, @사원코드         
						, @사원명
						, @변경전_본부             
						, @변경전_지점             
						, @변경전_센터             
						, @변경전_팀               

						, @변경전_본부명           
						, @변경전_지점명           
						, @변경전_센터명           
						, @변경전_팀명    

						, ''       
						, ''
			         
						, @사원코드         
						, @사원명           

						, @본부             
						, @지점             
						, @센터             
						, @팀               

						, @변경후_본부명           
						, @변경후_지점명           
						, @변경후_센터명           
						, @변경후_팀명          

						, ''         
						, ''         
						,  '조직이동' 
						, @등록사원코드      
                      -------------------------------------------

   --/////////////////////////////////////////////////////////////////////
 	  if @@ERROR > 0 begin
		 rollback tran
	  end
	  else begin
		 COMMIT TRAN

-- 2020.06.12 손혜진 추가 : 백지수과장 요청 - 조직 이동시 FC로 강등 	
UPDATE	 A
SET		 CD_AUTHORITY = '00090'
		,CD_ORG_AUTHORITY = '99'
		,NO_MODIST = @등록사원코드
		,DT_MODIFY = getdate()
FROM	SY_SYSUSER$$ A
WHERE	NO_EMP = @사원코드

-- 조직이동시 소속지점협회코드 공란처리 201007 이민희과장님과 유선상 협의 (2021.01.20 추가)
UPDATE	A
SET		소속지점협회코드 = null
		,수정사원코드 = @등록사원코드
		,수정일자 = getdate()
FROM	사원마스터 A
WHERE	사원코드 = @사원코드

/*	2020.06.12 손혜진 주석처리 : 백지수과장 요청 - 조직 이동시 강제 FC로 강등 	 
-- ################   권한과 실제 소속조직이 안맞을때 #################################

 -- 1. 권한은 팀레벨, 소속은 지점이상 => 강제로 FC 로 강등.------------------
 -- select a2.CD_AUTHORITY, a2.CD_ORG_AUTHORITY ,a.*
   update a2 
      set  CD_AUTHORITY= '00090' , CD_ORG_AUTHORITY = '99'
   from 사원마스터v a
     inner join SY_SYSUSER$$ a2 on a.사원코드 = a2.ID_USER
     inner join 점포마스터v b on a.직상점포코드 = b.점포코드 
    where a.권한코드 in ('00060','00061','00062','00063')  -- 팀레벨
      and b.점포레벨 < 6  -- 지점이상인 경우...
  -- and a.사원코드 ='M611224'


-- 2. 권한은 센터레벨, 소속은 지점이상 => 강제로 FC 로 강등. --------------
 -- select a2.CD_AUTHORITY, a2.CD_ORG_AUTHORITY 
 update a2 
    set  CD_AUTHORITY= '00090' , CD_ORG_AUTHORITY = '99'
   from 사원마스터v a
     inner join SY_SYSUSER$$ a2 on a.사원코드 = a2.ID_USER
     inner join 점포마스터v b on a.직상점포코드 = b.점포코드 
 where a.권한코드 in ('00050','00051','00052','00053')  -- 센터레벨
   and b.점포레벨 < 5  -- 지점이상인 경우...
  -- and a.사원코드 ='M611224'

  
 -- 3. 권한은 지점레벨, 소속은 본부이상 => 강제로 FC 로 강등.--------------
 -- select a2.CD_AUTHORITY, a2.CD_ORG_AUTHORITY ,a.*
    update a2 
       set  CD_AUTHORITY= '00090' , CD_ORG_AUTHORITY = '99'
   from 사원마스터v a
     inner join SY_SYSUSER$$ a2 on a.사원코드 = a2.ID_USER
     inner join 점포마스터v b on a.직상점포코드 = b.점포코드 
    where a.권한코드 in ('00040','00041','00042','00043')  -- 지점레벨
      and b.점포레벨 < 4  -- 지점이상인 경우...
  -- 지점스탭이라 놔둠...M430309 : 송미숙 , 지점스텝

-- ######################################################################################
*/
    /*
		 -- 변경된 조직구성으로 
		  -- 직책,직급,상위MGR 처리
			 update a 
				set 직급코드     = b.직급코드_new,
					직책코드     = b.직책코드_new,
					직책위임월   = @직책위임월 
					--멘토사원코드 = b.Mentor사번 ,
					--MP사원코드   = b.MP사번,
					--EP사원코드   = b.EP사번
			  from 사원점포변경이력 a
			   inner join 사원마스터v b on a.사원코드 = b.사원코드 
			  where a.사원코드 = @사원코드 
			   and a.일련번호 = ( select max(일련번호) from 사원점포변경이력 b
		                        where b.사원코드 = a.사원코드
							  )
				--and 종료년월 = '999912'
	  */

	  end
  end

end


 
