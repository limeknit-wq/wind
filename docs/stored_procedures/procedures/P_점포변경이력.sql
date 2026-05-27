
/********************************************************************************
* PROCEDURE Name:  [P_조직변경]
* author        :  IC,KIM
* version       :  1.0
* Created       :  2016.01.19
* Modify        :  
* Overview      :  조직이동 처리...
* INPUT         :  
* USED          :  
* Ex)           :  
* COMMENTS		:
*******************************************************************************/
 
  -- P_점포변경이력 'P','0000002853','0000000005','202005','조직이동',50130000000000,'admin'
   
   /* 
   delete a from 점포변경이력 a where 점포코드 ='0000000905' and 종료년월='999912'
   update a set 종료년월='999912' from 점포변경이력 a where 점포코드 ='0000000905'  
  select * from 점포변경이력 a where 점포코드 ='0000000905'  
  select *  
  -- update a
     set 회사코드='0000000001',채널='',본부='0000000011',지사='0000000205',지점='0000000278',팀='0000000905',직상점포코드='0000000278'
  from 점포마스터 a where 점포코드 ='0000000905'
  */


CREATE procedure [dbo].[P_점포변경이력]
	@GBN           varchar(1)  = 'P',    -- 처리구분.
	@점포코드      varchar(10) = '',     -- 조직코드	
	@직상점포코드  varchar(10) = '' ,    -- 상위조직코드
	@개편년월      varchar(6)  = '',     -- 개편년월.
	@개편사유      varchar(50) = '',     -- 개편사유.
	--@순서1         varchar =0,     -- 변경된 조직의 순서로..
	@순서3         NUMERIC(18,0) =0,     -- 변경된 조직의 순서로...
	@변경사원      varchar(10) = ''      -- 변경사원
as
 

declare @ERR_메시지   varchar(500)
declare @DT_FROM2  varchar(8),
        @DT_TO_CHK varchar(6)

set @DT_FROM2 = @개편년월 + '01'
set @DT_TO_CHK = convert(char(6),DATEADD(month,-1,@DT_FROM2),112)

 
   -- 개편년월이 현재월 이후여야함. 
   if convert(varchar(6),getdate(),112) > @개편년월 begin
      set @ERR_메시지 = '  조직 이동기준년월은 과거년월은 안됩니다.  확인후 다시 등록하세요 !! ' 
	  Raiserror(@ERR_메시지,16, -1, '', '', '')
	  return -1 
   end 

   if NOT EXISTS(select 'x' from 점포마스터 where 점포코드 = @점포코드 ) begin
      set @ERR_메시지 = '  등록된 점포조직이 아닙니다. 조직 확인후 다시 등록하세요 !! ' 
	  Raiserror(@ERR_메시지,16, -1, '', '', '')
	  return -1 
   end 
       
if @GBN = 'P'  -- '개별'
begin

 -- 맨마직막 조직이 변경하려는 조직과 같을경우..처리..
 if exists ( select 'x' from 점포마스터 a where a.점포코드 = @점포코드 and 직상점포코드 = @직상점포코드)
 begin
        set @ERR_메시지 = '  이미 변경반영된 점포조직입니다. 점포조직 확인후 다시 등록하세요 !! ' 
	    Raiserror(@ERR_메시지,16, -1, '', '', '')
	    return -1
 end    
 -- 해당월에 변경건이 있는지 체크...
 if exists ( select 'x' from 점포변경이력 a where a.점포코드 = @점포코드 and a.시작년월 = @개편년월)
 begin
     set @ERR_메시지 = '  해당월에 이미 변경된 점포조직이 있습니다.  점포조직 확인후 다시 등록하세요 !! ' 
	  Raiserror(@ERR_메시지,16, -1, '', '', '')
	  return -1
 end
 /* 
 -- 이동하려는 조직에 사원이 딸려있는지 체크...
 if exists ( select 'x' from HU_PERSON_MST a where a.조직코드 = @조직코드 )
 begin
     set @ERR_메시지 = '  이동하려는 조직에 소속된 사원이 있습니다.  사원이동후 다시 이동하세요 !! ' 
	  Raiserror(@ERR_메시지,16, 1, '', '', '')
	  return 
 end
 */ 

  -- 조직마스터에도 현재 조직으로 넣어준다...og_dept_mst 에는 항상 현재조직..  
  declare @회사코드   varchar(10)='',
          @사업단     varchar(10)='',
		  @본부       varchar(10)='', 
		  @지점       varchar(10)='',  
		  @센터       varchar(10)='',
		  @팀         varchar(10)='',
		  @점포코드01 varchar(10)='',
		  @점포코드02 varchar(10)='',
		  @점포코드03 varchar(10)='',
		  @점포코드04 varchar(10)='',
		  @점포코드_TEMP nvarchar(10) = '',  -- 임시, 조직코드 
		  @점포분류   nvarchar(5)='' ,		   

		  @변경전_사업단명 varchar(50),          
		  @변경전_본부명   varchar(50),                    
		  @변경전_지점명   varchar(50),  
		  @변경전_센터명   varchar(50),
		  @변경전_팀명     varchar(50),     
		  
		  @변경전_사업단 varchar(50),          
		  @변경전_본부   varchar(50),                    
		  @변경전_지점   varchar(50),  
		  @변경전_센터   varchar(50),
		  @변경전_팀     varchar(50),  
		  
		  @변경후_사업단명 varchar(50),          
		  @변경후_본부명   varchar(50),                    
		  @변경후_지점명   varchar(50),  
		  @변경후_센터명   varchar(50),
		  @변경후_팀명     varchar(50),     
		  
		  @변경후_사업단 varchar(50),          
		  @변경후_본부   varchar(50),                    
		  @변경후_지점   varchar(50),  
		  @변경후_센터   varchar(50),
		  @변경후_팀     varchar(50), 
		  
		  @변경일자 varchar(8) = convert(varchar(8), getdate(), 112),
		  @사원명   varchar(20)  ,
		  
		  @직급코드 varchar(10),
		  @직책코드 varchar(10),
		  @직책위임월 varchar(6)  ,
		  @직상순서3  numeric(18,0)=0 


-- 상위조직코드 찾기.. 
		   if not Exists(select 'x' from 점포마스터 where 점포코드 =  @직상점포코드 ) 
		   begin
   			  Raiserror(' 상위 점포조직이 없습니다....',16, 1, '', '', '')
			  return
		   end
			
			     set @점포코드_TEMP = @점포코드 

				  select
				      @변경전_사업단명 = 사업단명,
				      @변경전_본부명   = 본부명,                   
		              @변경전_지점명   = 지점명, 
					  @변경전_센터명   = 센터명,    
		              @변경전_팀명     = 팀명,     
		              
		              @변경전_사업단  = 사업단,
					  @변경전_본부    = 본부,
		              @변경전_지점    = 지점,
		              @변경전_센터    = 센터,
		              @변경전_팀      = 팀
				 from 점포마스터v
				where 점포코드 =  @점포코드 -- 현재 조직코드.... 

				 select
				      @회사코드  =isnull(회사코드  ,''),
					  @사업단    =isnull(사업단    ,''),
					  @본부      =isnull(본부      ,''), 
					  @지점      =isnull(지점      ,''),
					  @센터      =isnull(센터      ,''),
					  @팀        =isnull(팀        ,''),
					  @점포코드01=isnull(점포코드01,''),
					  @점포코드02=isnull(점포코드02,''),
					  @점포코드03=isnull(점포코드03,''),
					  @점포코드04=isnull(점포코드04,''),
					  @점포분류 = 점포분류,
					  @직상순서3 = 순서3
				 from 점포마스터v
				where 점포코드 =  @직상점포코드 -- 상위코드로... 
				 
				 /*
				  if exists(select 'x' FROM  점포마스터_시점별v  WHERE 직상점포코드 = @직상점포코드 and @개편년월 between 시작년월 and  종료년월)

				     SELECT @순서3 = MAX(순서3) FROM  점포마스터_시점별v  WHERE 직상점포코드 = @직상점포코드 and @개편년월 between 시작년월 and  종료년월
					 --  select * from 점포마스터_시점별v where @개편년월 between 시작년월 and  종료년월

				  else
				     set @순서3 =  @직상순서3 
                */

				-- 직상점포의 점포분류체크해서, 아래단계로 넣어주면됨 
				if @점포분류 = '00' begin -- 본사아래로, 사업단이 옮겨감.. 
				    -- set @본부 = @점포코드  -- // 임시로, 채널이 없기 때문에..
					  Raiserror(' 사업단레벨에서 이동은 안됩니다....',16, 1, '', '', '')
				      return
                end

				if @점포분류 = '01' -- 사업단 아래로,, 본부가 이동 
				begin
				   set @본부 = @점포코드
				   --set @순서3 = @순서3+10000000000  -- 11칸.
                end

                if @점포분류 = '02' begin -- 본부 아래로, 지점이 이동.  
				   begin 
				    set @지점 = @점포코드   
					--set @순서3 = @순서3+ 10000000  -- 8칸  
				   end
                end

				if @점포분류 = '04' -- 지점 아래로...센터이 옮겨간다
				  begin 
				   set @센터 = @점포코드
				   --set @순서3 = @순서3 + 100000  -- 6칸
                end 

                if @점포분류 = '05' -- 센터 아래로...팀이 옮겨간다
				  begin 
				   set @팀 = @점포코드
				   --set @순서3 = @순서3 + 100
                  end
				  
                
				    
   --/////////////////////////////////////////////////////////////////////

 -- else begin
  begin Tran

    -- 조직마스터에 조직정보 변경...
    update a set 
	         회사코드     = @회사코드  ,
	         채널         = @사업단    ,  -- 사업단
			 본부         = @본부      ,  -- 본부
			 사업단       = ''         ,
			 지사         = @지점      ,  -- 지점
			 지점         = @센터      ,  -- 센터
			 팀           = @팀        ,  -- 팀
			 점포코드01   = @점포코드01,
			 점포코드02   = @점포코드02,
			 점포코드03   = @점포코드03,
			 점포코드04   = @점포코드04,
			 직상점포코드 = @직상점포코드,
			 최종개편사유 = @개편사유,
			 최종개편일   = @개편년월,
			-- 순서1 = @순서1,
			 순서3 = @순서3
	    from 점포마스터 a
	   where a.점포코드 = @점포코드 
	    
  -- /// 조직변경이력 생성
  -- 종료일자 셋팅...
   update a
      set a.종료년월 = convert(char(6),DATEADD(month,-1,@DT_FROM2),112)
     from 점포변경이력 a
    where a.점포코드 = @점포코드
	  and a.종료년월 = ( select max(종료년월) from 점포변경이력 b
		                  where b.점포코드 = a.점포코드)
   -- 신규이력 등록... SELECT * FROM 조직변경이력
   insert into 점포변경이력(점포코드, 시작년월,종료년월,개편일자,개편구분,개편사유,
                     회사코드           
				    ,채널          -- 사업단
				    ,본부          -- 본부
				    ,사업단        --
				    ,지사          -- 지점
				    ,지점          -- 센터
				    ,팀            -- 팀
				    ,점포코드01  
				    ,점포코드02  
				    ,점포코드03  
				    ,점포코드04
					,직상점포코드 
					,순서 
					,등록사원코드,등록일자,수정사원코드,수정일자 ) 
   select @점포코드,
          @개편년월,  --CONVERT(NVARCHAR(8), getDate(), 112),
		  '999912',
		  CONVERT(NVARCHAR(8), getDate(), 112),'00','조직변경', --DT_TO,개편년월,CHANGEGBN,REMARK,
		             '0000000000' 회사코드         
		            ,@사업단
		            ,@본부
		            ,''    
		            ,@지점 
		            ,@센터
		            ,@팀
		            ,@점포코드01
		            ,@점포코드02
		            ,@점포코드03
		            ,@점포코드04
					,@직상점포코드	
					,@순서3	  
		            ,@변경사원,getdate()--@DT_REGIST,
		            ,@변경사원,getdate() --@DT_MODIFY 
  -- //////////////////////////////////////////////////////////////////////////////////////////////////////////////////
  /*
         --   
		 select *   -- update a set 종료년월 ='999912'  
		 -- delete a
		 from 점포변경이력 a where 점포코드 ='0000003123' and 일련번호 =4158
  
        update a set 직상점포코드 ='0000000058',순서3=70012160000000
		select *
		from 점포마스터 a where 점포코드 ='0000003123'
		 
		 select * from 사원점포변경이력 where 사원코드 ='M811021'
	*/	 

  -- 조직에 딸린 사원 조직변경이력 생성..
  if exists ( select 'x' from 사원점포변경이력 a where a.직상점포코드 = @점포코드 and 종료년월 ='99991231' )
     begin 
		  
		  select 사원코드, 일련번호, isnull(회사코드,'0000000000') 회사코드 
		        , @사업단 as 사업단
		        , @본부   as 본부
				, @지점   as 지점
				, @센터   as 센터
				, @팀     as 팀
				, 직상점포코드, 직급코드, 직책코드, 직책위임월 
				, 시작년월 
		    into #tmp_person 
		    from 사원점포변경이력 a	    
		   where a.직상점포코드 =  @점포코드
			 and a.종료년월 = ( select max(종료년월) from 사원점포변경이력 b
								  where b.사원코드 = a.사원코드
							  ) 
		   
		 --1.사원마스터 변경..
		 update a 
		    set 직상점포   = b.직상점포코드,
			    점포코드   = b.지점        ,
			    회사코드   = b.회사코드    , 
				채널       = b.사업단      ,
			    본부       = b.본부        ,  
			    지사       = b.지점        ,
				지점       = b.센터        ,
			    팀         = b.팀         
		   from 사원마스터$$ a, #tmp_person b 
		   where a.사원코드 = b.사원코드

          -- 2. 조직변경이력 생성
		   update a
		      set a.종료년월 = case when left(b.시작년월,6) = @개편년월
			                        then b.시작년월   -- 같은월이면...
									else convert(char(8),DATEADD(day,-1,@DT_FROM2),112) end
		     from 사원점포변경이력 a, #tmp_person b
		    where a.사원코드 = b.사원코드
			  and a.종료년월 = ( select max(종료년월) from 사원점포변경이력 b
								  where b.사원코드 = a.사원코드)
			

		   insert 사원점포변경이력
				  (사원코드, 시작년월,종료년월,변경일자,변경구분,변경사유 
				    ,회사코드 
					,채널   -- 사업단
				    ,본부   -- 본부
					,지사   -- 지점
				    ,지점   -- 센터
				    ,팀     -- 팀 			    
					,직상점포코드 
					,직급코드  
				    ,직책코드 
					,직책위임월  
					,등록사원코드,등록일자,수정사원코드,수정일자  )
		   select   b.사원코드,
				    -- @개편년월,  --CONVERT(NVARCHAR(8), getDate(), 112),
					case when left(시작년월,6) = @개편년월 then convert(char(8),DATEADD(day,+1,시작년월),112)
					     else @DT_FROM2 end,
				    '99991231',
				     CONVERT(NVARCHAR(8), getDate(), 112),'00','조직변경' --@개편사유, --DT_TO,개편년월,CHANGEGBN,REMARK,
				    ,b.회사코드   
					,b.사업단 
				    ,b.본부       
				    ,b.지점 
					,b.센터 
				    ,b.팀  
					,b.직상점포코드 
					,b.직급코드
					,b.직책코드
					,b.직책위임월  
				    ,@변경사원,getdate() 
				    ,@변경사원,getdate()  
			 from   #tmp_person b  

			 -- E: 조직이동 ,  --------------------------------
			  INSERT INTO SY_사원정보변경이력
                (  주민번호                 -- NO_RES
                ,  변경구분코드             -- GB_HISTORY

                ,  변경전_사원코드          -- BF_NO_EMP
                ,  변경전_사원명            -- BF_NM_KORNAME

                ,  변경전_본부 
				,  변경전_지사              --  
                ,  변경전_지점              -- BF_CD_BRANCH
                ,  변경전_팀                -- BF_CD_TEAM
				,  변경전_본부명 
				,  변경전_지사명              --  
                ,  변경전_지점명              -- BF_CD_BRANCH
                ,  변경전_팀명                -- BF_CD_TEAM


                ,  변경전_직책코드          -- BF_CD_JOBRES
                ,  변경전_권한그룹          -- BF_CD_AUTORITY
                
				,  변경일자_구분코드관련일  -- HISTORY_DATE

                ,  변경후_사원코드          -- AF_NO_EMP
                ,  변경후_사원명            -- AF_NM_KORNAME

				,  변경후_본부 
                ,  변경후_지사               --  
                ,  변경후_지점              -- AF_CD_BRANCH
                ,  변경후_팀                --  AF_CD_TEAM
				,  변경후_본부명 
                ,  변경후_지사명               --  
                ,  변경후_지점명              -- AF_CD_BRANCH
                ,  변경후_팀명                --  AF_CD_TEAM

                ,  변경후_직책코드          -- AF_CD_JOBRES
                ,  변경후_권한그룹          -- AF_CD_AUTORITY
                ,  비고                     -- ETC_MEMO

                ,  등록사원코드             -- NO_REGIST
                ,  등록일자                 -- DT_REGIST
                ,  수정사원코드             -- NO_MODIFY
                ,  수정일자                 -- DT_MODIFY
                )
          select
		          '' 
				, 'E'

				, a.사원코드
				, a.사원명 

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
				
				, @변경일자                 -- B => 재입사일, C => 퇴사일, D:팀이동일

				, a.사원코드
				, a.사원명
				 
				, b.본부 
				, b.지점
				, b.센터
				, b.팀
				, '' 
				, ''
				, ''
				, ''

				, ''
				, ''
				, '조직이동'
				, @변경사원
				, getdate()
				, @변경사원
				, getdate()
              from 사원마스터 a, #tmp_person b where a.사원코드 = b.사원코드
			   
                      -------------------------------------------

	 end 
  --//////////////////////////////////////////////////////////////////////////////////////////////////////////////////// 


  if @@ERROR > 0 begin
	 rollback tran
	 --Raiserror('  사원조직이동시,,, 오류발생 되었습니다....',16, 1, '', '', '');
	 --return;
  end
  else begin

	 COMMIT TRAN

	  
	  /*
	     declare @하위_점포코드    varchar(10)='',
		         @하위_직상점포    varchar(10)='',
				 @하위_순서3       NUMERIC(18,0) =0 ,
				 @하위순서더하기   NUMERIC(18,0) =0 
		*/		  

		  -- //  하위조직이 있는지 찾아서 직하위조직 변경할것 
		 if exists(select 'x' FROM  점포마스터_시점별v  WHERE 직상점포코드 = @점포코드 and @개편년월 between 시작년월 and  종료년월) begin
		    /*
			-- 직상점포 순서 따라가기...
			 select @하위_순서3 = 순서3, 
			       @하위순서더하기 = 
				        --case when 점포분류='05' then 10000 else 100 end 
				    	case 점포분류 when '01' then 10000000000
						              when '02' then 10000000
									  when '04' then 100000
									  when '05' then 100 
						end
			  from 점포마스터_시점별v where 점포코드 = @점포코드 and @개편년월 between 시작년월 and  종료년월
			  
			 /*
			 select  순서3, 
			          순서3+case when 점포분류='05' then 10000 else 100 end 
			  from 점포마스터 where 점포코드 =  '0000000539'
			  */
			 */ 
		   -- 순서셋팅  
			/*select 점포코드,직상점포코드, 레벨
			  into #tmp_하위조직 
			 from dbo.F_ORG_TopDown_현시점(@점포코드) a where 점포코드 <> @점포코드
			  order by 레벨 
              
			  declare @레벨 varchar(10),
			          @맨처음하위점포순서 numeric(18,0) , 
					  @i int=0,
			          @이전_레벨 varchar(10),
					  @이전_직상점포 varchar(10),
					  @이전_순서3    numeric(18,0),
					  @Min_레벨   varchar(10)

			  -- 맨처음은... 순서를 넣어준다..
			  set @맨처음하위점포순서  = @하위_순서3 + @하위순서더하기 
			  set @하위_순서3 = @맨처음하위점포순서
			  */
			   
                declare @하위_점포코드    varchar(10)='',
		         @하위_직상점포    varchar(10)='',
				 @하위_순서3       NUMERIC(18,0) =0 ,
				 @하위순서더하기   NUMERIC(18,0) =0 ,
				 @레벨 varchar(10),
				 @Min_레벨   varchar(10)

			  --////  순서 셋팅 시작  =======================================================================================
			 
					select 점포코드,직상점포코드, 레벨, @순서3 as 상위순서 
					       , @순서3 +
						         case 레벨  when '2' then 10000000000
											when '4' then 10000000
											when '5' then 100000
											when '6' then 100 
									end *
						   ROW_NUMBER() over(partition by 직상점포코드  order by 직상점포코드)
						   as 기본하위순서, 
						         case 레벨  when '2' then 10000000000
											when '4' then 10000000
											when '5' then 100000
											when '6' then 100 
									end *
						   ROW_NUMBER() over(partition by 직상점포코드  order by 직상점포코드)
						   as 최종하위순서
			         into #tmp_하위조직순서		  -- drop table #tmp_하위조직순서
			         from dbo.F_ORG_TopDown_현시점(@점포코드) a where 점포코드 <> @점포코드
			         order by 레벨 

			    select @Min_레벨 = min(레벨) from #tmp_하위조직순서

				if @Min_레벨 = '2' begin  -- 사업단레벨 이동시 순서셋팅
					update a set 최종하위순서 = 기본하위순서  from #tmp_하위조직순서 a where  레벨 = '2'
					
					--select b.최종하위순서, a.최종하위순서 , a.점포코드, a.직상점포코드
					  update a set 최종하위순서 = b.최종하위순서 + a.최종하위순서
					  from   #tmp_하위조직순서 a
					     inner join #tmp_하위조직순서 b on a.직상점포코드 = b.점포코드 and b.레벨 ='2'
					 where a.레벨 = '4'
                end

				if @Min_레벨 = '4' begin -- 본부레벨 이동시 셋팅
					update a set 최종하위순서 = 기본하위순서  from #tmp_하위조직순서 a where  레벨 = '4'
					
					--select b.최종하위순서, a.최종하위순서 , a.점포코드, a.직상점포코드
					  update a set 최종하위순서 = b.최종하위순서 + a.최종하위순서
					  from   #tmp_하위조직순서 a
					     inner join #tmp_하위조직순서 b on a.직상점포코드 = b.점포코드 and b.레벨 ='4'
					 where a.레벨 = '5'
                end
				if @Min_레벨 = '5' begin -- 지점레벨 이동시 셋팅  
					update a set 최종하위순서 = 기본하위순서  from #tmp_하위조직순서 a where  레벨 = '5'
					
					--select b.최종하위순서, a.최종하위순서 , a.점포코드, a.직상점포코드
					  update a set 최종하위순서 = b.최종하위순서 + a.최종하위순서
					  from   #tmp_하위조직순서 a
					     inner join #tmp_하위조직순서 b on a.직상점포코드 = b.점포코드 and b.레벨 ='5'
					 where a.레벨 = '6'
                end
				
				-- 팀은 한번으로 끝남.
					 
               select * from  #tmp_하위조직순서
			   --- 순서 셋팅 종료 =================================================================================

			   -- 하위조직에 반영하기 Start 
			  DECLARE AA CURSOR FOR  --////////////////////////////////////////////////////
				 -- 하위조직 가져와서 조직변경이력생성, sp 호출하기.
				   select 점포코드,직상점포코드, 레벨, 최종하위순서 from #tmp_하위조직순서 order by 레벨 , 직상점포코드 

					OPEN AA;
	     		  
					FETCH AA INTO  @하위_점포코드,@하위_직상점포,@레벨 ,@하위_순서3;
	     
					WHILE @@fetch_status <> -1
					BEGIN
					   
                        exec P_점포변경이력_하위조직 'A',@하위_점포코드,@하위_직상점포,@개편년월, @하위_순서3, @개편사유, @변경사원
                          
					FETCH AA INTO  @하위_점포코드,@하위_직상점포,@레벨,@하위_순서3;
	     
			        END
	    
			   CLOSE AA;
			   DEALLOCATE AA;  	  
             --////////////////////////////////////////////////////////////////////////////
		 end

  end
end 
/*
 drop table 점포변경이력_로그

 create table 점포변경이력_로그(
 일련번호        int identity(1,1) ,
 점포코드        varchar(10) null,
 직상점포코드    varchar(10) null,
 레벨            varchar(10),
 처리번호        int,
 개편년월        varchar(10) null,
 하위순서        numeric(18,0) default 0,
 변경사원        varchar(10),
 작업일자        datetime default getdate()
 )
 */

  -- select * from 점포변경이력_로그