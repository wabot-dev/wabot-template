import { chatBot, ChatBot, chatController, cmd, type IReceivedMessage } from '@wabot-dev/framework'
import { NovaMindset } from './NovaMindset'

/**
 * Connects Nova to a channel. `@cmd()` is the local terminal channel — run the
 * app with `npm run dev`, then `npm run cmd` in a second terminal to chat.
 *
 * Other channels are just more handlers on this class and the same bot answers
 * there: `@socket({ namespace })` or `@whatsApp(...)` from `@wabot-dev/framework`,
 * `@telegram()` from `@wabot-dev/framework/telegram` (after `npm install grammy`),
 * `@wasender()` from `@wabot-dev/framework/wasender` (after `npm install wasenderapi`).
 */
@chatController()
export class NovaChatController {
  constructor(@chatBot(NovaMindset) private nova: ChatBot) {}

  @cmd()
  async onMessage(context: IReceivedMessage) {
    await this.nova.sendMessage(context.message, async (reply) => {
      await context.reply(reply)
    })
  }
}
