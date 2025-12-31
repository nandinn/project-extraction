<script lang="ts">
  import { xpStore } from "@/stores/xp";

  $: ({ xp, xpMax, visible } = $xpStore);
</script>

{#if visible}
  <div class="flex flex-col items-center gap-2">
    <div
      class="w-[8.75rem] h-10 flex-shrink-0 rounded-[0.3125rem] border-[.0625rem] border-solid border-[rgba(255,255,255,0.06)] bg-[rgba(0,_0,_0,_0.40)] flex items-center justify-center"
    >
      <h1
        class="text-[#FFF] text-[1rem] not-italic font-extrabold leading-[normal] gang"
      >
        + <span>{xp}</span> XP
      </h1>
    </div>

    {#if xpMax > 0}
      <div
        class="w-[8.75rem] h-2 bg-[rgba(255,255,255,0.1)] rounded-full overflow-hidden"
      >
        <div
          class="h-full bg-[#0077F3] transition-all duration-300"
          style="width: {Math.min((xp / xpMax) * 100, 100)}%"
        ></div>
      </div>
    {/if}
  </div>
{/if}
