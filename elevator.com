< THE SYMBOL TABLE >  elevator.com  --  emu8086 assembler version: 4.08 
===================================================================================================
Name                     	Offset    	Size      	Type      	Segment   
===================================================================================================
IDLE_LOOP                	00102     	-1        	LABEL     	(NOSEG)   
MOVE_LOOP                	0012B     	-1        	LABEL     	(NOSEG)   
STEP_UP                  	0013C     	-1        	LABEL     	(NOSEG)   
PRINT_STEP               	00145     	-1        	LABEL     	(NOSEG)   
DELAY_500                	0014E     	-1        	LABEL     	(NOSEG)   
ARRIVED_STATE            	00152     	-1        	LABEL     	(NOSEG)   
EXIT_PROG                	0015B     	-1        	LABEL     	(NOSEG)   
MSG_PROMPT               	0015C     	1         	VAR       	(NOSEG)   
MSG_INPUT                	00173     	1         	VAR       	(NOSEG)   
MSG_UP                   	0018F     	1         	VAR       	(NOSEG)   
MSG_DOWN                 	001B1     	1         	VAR       	(NOSEG)   
MSG_ARRIVE               	001D5     	1         	VAR       	(NOSEG)   
===================================================================================================
[ 9/25/2026  --  9:30:45 PM ] 
< END >
 
