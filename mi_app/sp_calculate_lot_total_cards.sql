CREATE OR REPLACE FUNCTION public.sp_calculate_lot_total_cards(p_figurita_lot_id integer)
 RETURNS integer                                                    
 LANGUAGE plpgsql                                                   
AS $function$                                                       
DECLARE                                                             
    v_total INTEGER;                                                
BEGIN                                                               
                                                                    
    SELECT COALESCE(                                                
        SUM(                                                        
            (                                                       
                CAST(to_card_number AS INTEGER)                     
                -                                                   
                CAST(from_card_number AS INTEGER)                   
                + 1                                                 
            ) * quantity                                            
        ),                                                          
        0                                                           
    )                                                               
    INTO v_total                                                    
    FROM figurita_lot_generation_rules                              
    WHERE figurita_lot_id = p_figurita_lot_id;                      
                                                                    
    RETURN v_total;                                                 
                                                                    
END;                                                                
$function$                                                          