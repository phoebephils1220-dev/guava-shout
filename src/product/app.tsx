import type { Address } from "viem";
import { Megaphone } from "lucide-react";
import { GuavaShoutc186Abi, GuavaShoutc186Address } from "../contracts";
import { chain, publicClient } from "../lib/chain";
import { G, P, T, day, gd, left, none, same, who, type Act, type Ctx, type Product, type View } from "../studio/kit";

const address = GuavaShoutc186Address[chain.id];
const load = (user: Address, at: bigint) => publicClient.readContract({ address: address!, abi: GuavaShoutc186Abi, functionName: "look", args: [user, at], authorizationList: undefined });
type Data = Awaited<ReturnType<typeof load>>;
const NOBODY = "0x" + "0".repeat(40) as Address;
const blank = { oneProof: "", twoProof: "", oneGood: false, twoGood: false, length: 259200n };
const sample: Data = { time: T, pages: 1n, swaps: 22n, finished: 17n, done: 3n, safe: G(1800), list: [{ ...blank, id: 21n, one: P(1), two: P(2), oneDoes: "A story about your braids page", twoDoes: "A reel using my beat", twoProof: "https://instagram.com/reel/abc", deposit: G(300), ends: T + 120000n, state: 1 }, { ...blank, id: 20n, one: P(3), two: NOBODY, oneDoes: "Pin your event for a week", twoDoes: "Shout out our bake sale", deposit: G(150), ends: 0n, state: 0 }] };
const safeLink = (link: string) => /^https:[/][/][^ ]+[.][^ ]+$/.test(link);

function view({ d, me, now }: Ctx<Data>): View {
  const s = d.list.find((x) => x.state === 1 && (same(x.one, me) || same(x.two, me))) ?? d.list.find((x) => x.state < 2), mine = s && s.state === 1 && (same(s.one, me) || same(s.two, me)), one = s && same(s.one, me), over = mine && now >= Number(s.ends);
  const iPosted = mine && Boolean(one ? s.oneProof : s.twoProof), theyPosted = mine && (one ? s.twoProof : s.oneProof), iSaid = mine && (one ? s.oneGood : s.twoGood);
  type Swap = Data["list"][number];
  const post = (x: Swap): Act => ({ label: "I’ve posted it", done: "They’ll check it now", method: "posted", fields: [{ key: "link", label: "Link to your post", kind: "text", hint: "https://…" }], args: (f) => { if (!safeLink(f.text("link"))) throw new Error("The link needs to start with https://"); return [x.id, f.text("link")]; } });
  const good = (x: Swap): Act => ({ label: "Looks good", done: "Thanks for checking", method: "looksGood", args: () => [x.id] });
  /** What a swap that isn't the one up top still needs from this person. */
  const mineToDo = (x: Swap): (Act | false)[] => { const a = same(x.one, me), b = same(x.two, me); return x.id === s?.id || x.state !== 1 || now >= Number(x.ends) || (!a && !b) ? [] : [!(a ? x.oneProof : x.twoProof) && post(x), Boolean(a ? x.twoProof : x.oneProof) && !(a ? x.oneGood : x.twoGood) && good(x)]; };
  const offer: Act = { label: "Offer a swap", done: "Your offer is up", method: "offer", fields: [{ key: "i", label: "I’ll post…", kind: "text", hint: "A story about your page" }, { key: "you", label: "You’ll post…", kind: "text", hint: "A reel using my beat" }, { key: "deposit", label: "Deposit each (G$)", kind: "gd", hint: "100" }, { key: "days", label: "Time to do it", kind: "pick", start: "3", options: [["1", "1 day"], ["3", "3 days"], ["7", "1 week"]] }], args: (f) => [f.text("i"), f.text("you"), f.gd("deposit"), f.int("days")], spend: (f) => f.gd("deposit") };
  return {
    scene: <div className="swap"><div className="side"><small>{s ? who(s.one, me) : "You"}</small>{s?.oneDoes ?? "What you’ll post"}<small>{s?.oneProof ? "Posted" : "Not yet"}</small></div><svg className="arrows" viewBox="0 0 54 54" aria-hidden><path d="M8 20h32l-9-9M46 34H14l9 9" fill="none" stroke="var(--accent)" strokeWidth="6" strokeLinecap="round" strokeLinejoin="round" /></svg><div className="side"><small>{s && !none(s.two) ? who(s.two, me) : "Them"}</small>{s?.twoDoes ?? "What they’ll post"}<small>{s?.twoProof ? "Posted" : "Not yet"}</small></div></div>,
    stats: [["Deposits held", gd(d.safe)], ["Swaps finished", String(d.finished)], ["You kept", String(d.done)]],
    title: !mine ? "Find your shout partner" : over ? "Time’s up" : !iPosted ? "Your turn to post" : theyPosted ? (iSaid ? "Waiting for their OK" : "Check their post") : "Waiting for their post", text: !mine ? "Offer a swap, or take one below." : over ? "Settle it now. Deposits go by who posted." : (!iPosted ? "Post “" + (one ? s.oneDoes : s.twoDoes) + "”, then paste the link. " : theyPosted && !iSaid ? "Open their link below and see if it’s what they promised. " : "") + left(s.ends, now) + " left.",
    acts: [mine && over && { label: "Settle it", done: "Settled", method: "settle", args: () => [s.id] }, mine && !over && !iPosted && post(s), mine && !over && theyPosted && !iSaid && good(s), !mine && offer],
    extra: mine && theyPosted && safeLink(theyPosted) && <section className="panel"><h2>Their post</h2><a href={theyPosted} target="_blank" rel="noreferrer nofollow">Open it</a></section>,
    list: { title: "Swaps", empty: "No offers yet. Make the first.", cards: d.list.filter((x) => x.state !== 3).map((x) => ({ id: String(x.id), title: "“" + x.oneDoes + "” for “" + x.twoDoes + "”", value: gd(x.deposit), tag: ["Open", "On", "Done"][x.state], tone: x.state === 0 ? "good" : undefined, note: "by " + who(x.one, me), more: x.id !== s?.id && (same(x.one, me) || same(x.two, me)) && safeLink(same(x.one, me) ? x.twoProof : x.oneProof) ? <a href={same(x.one, me) ? x.twoProof : x.oneProof} target="_blank" rel="noreferrer nofollow">Open their post</a> : undefined, acts: [...mineToDo(x), x.state === 0 && !same(x.one, me) && { label: "Take this swap", done: "It’s on", method: "accept", args: () => [x.id, x.deposit], spend: x.deposit }, x.state === 0 && same(x.one, me) && { label: "Take it down", done: "Deposit returned", method: "takeDown", args: () => [x.id] }, x.state === 1 && now >= Number(x.ends) && { label: "Settle it", done: "Settled", method: "settle", args: () => [x.id] }] })) },
  };
}

export const product: Product<Data> = { address, abi: GuavaShoutc186Abi, icon: Megaphone, load, sample, view,
  layout: [["chat",["words","picture","scene","stats"]],["box",["next","extra"]],["past",["list","how"]]],
  how: [
  "Say what you’ll post for them and what you want in return.",
  "Someone takes the swap, and you both put down the same deposit.",
  "Post, then paste the link to prove it.",
  "Each of you checks the other’s post. When both say it’s good, both deposits go back.",
  "If only one of you posts in time, that person gets both deposits. If you both posted, or neither did, everyone gets their own back."
] };
