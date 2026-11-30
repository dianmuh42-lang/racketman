export const WHATSAPP_DESTINATION = 'https://wa.me/6282264598339';
export function directWhatsAppUrl(message: string) {
 return `${WHATSAPP_DESTINATION}?text=${encodeURIComponent(message)}`;
}
export const REPAIR_WHATSAPP_URL = directWhatsAppUrl("Hi RACKETMAN! I'd like an assessment of my damaged racket. I'll attach photos of the front, back and a close-up of the damage here. Could you advise whether it can be repaired, the estimated price and turnaround time, and arrange a meeting to inspect it?");
export const DONATE_WHATSAPP_URL = directWhatsAppUrl("Hi RACKETMAN! I'd like to donate my racket to the School Initiative. I'll attach photos of its condition here. Please let me know how to arrange the donation.");
export const PARTNER_WHATSAPP_URL = directWhatsAppUrl("Hi RACKETMAN! I'm interested in becoming a partner and supporting the RACKETMAN School Initiative. Could we discuss how my club or business can get involved?");
const text = (value: unknown) => typeof value === 'string' ? value.trim() : '';
export function enquiryValidation(data: Record<string, unknown>, booking: boolean) {
 if (!text(data.name)) return {step:0,message:'Please enter your full name.'};
 if (!text(data.phone)) return {step:0,message:'Please enter your WhatsApp number, including the country code.'};
 if (!/^[+\d\s().-]+$/.test(text(data.phone)) || !/^\d{7,15}$/.test(text(data.phone).replace(/\D/g,''))) return {step:0,message:'Please enter a valid WhatsApp number, for example +62 812 3456 7890.'};
 if (booking && !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(text(data.email))) return {step:0,message:'Please enter a valid email address.'};
 if (booking && !text(data.brand)) return {step:1,message:'Please choose or enter your racket brand.'};
 if (booking && !text(data.model)) return {step:1,message:'Please enter your racket model and year, or write “year unknown”.'};
 if (booking && !text(data.problem)) return {step:2,message:'Please select the issue with your racket.'};
 if (booking && data.problem === 'Other' && !text(data.problemDetails)) return {step:2,message:'Please describe the issue with your racket.'};
 return null;
}
export function enquiryWhatsAppUrl(data: Record<string, unknown>, photoNames: string[] = []) {
 const fields = [['Name',data.name],['WhatsApp Number',data.phone],['Email',data.email],['Service',data.service],['Racket Brand',data.brand],['Racket Model & Year',data.model]];
 const lines = ['*New Racket Enquiry*','',...fields.map(([label,value])=>`${label}: ${text(value)||'Not specified'}`)];
 for (const [label,value] of [['Racket Age',data.age],['Issue',data.problem],['Issue Details',data.problem==='Other'?data.problemDetails:''],['Delivery Preference',data.fulfilment]]) if (text(value)) lines.push(`${label}: ${text(value)}`);
 lines.push(`Additional Notes: ${text(data.message)||'None'}`);
 if (photoNames.length) lines.push('',`Selected Photos: ${photoNames.join(', ')}`,'Photos must be attached separately in WhatsApp.');
 return `${WHATSAPP_DESTINATION}?text=${encodeURIComponent(lines.join('\n'))}`;
}
