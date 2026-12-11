import { formBindingData, formInfo, formProvider, FormExtensionAbility } from '@kit.FormKit'
import { preferences } from '@kit.ArkData'
import { Want } from '@kit.AbilityKit'
import { CardData, FormService } from '../service/FormService'
import { StorageService } from '../storage/StorageService'
import { UserData } from '../model/UserData'

const PREFERENCES_NAME: string = 'fishleek_data'
const USER_DATA_KEY: string = 'user_data'

export default class LeekFormAbility extends FormExtensionAbility {
  onAddForm(want: Want): formBindingData.FormBindingData {
    const data: UserData = this.readUserData()
    const cardData: CardData = FormService.buildCardData(data, FormService.getSessionMinutes(data))

    try {
      const formId: string = want.parameters?.[formInfo.FormParam.IDENTITY_KEY] as string
      if (formId !== undefined && formId.length > 0) {
        formProvider.setFormNextRefreshTime(formId, 5)
      }
    } catch (err) {
      console.error(`Failed to set form refresh time: ${JSON.stringify(err)}`)
    }

    return formBindingData.createFormBindingData(cardData)
  }

  onUpdateForm(formId: string): void {
    try {
      const data: UserData = this.readUserData()
      const cardData: CardData = FormService.buildCardData(data, FormService.getSessionMinutes(data))
      const bindingData: formBindingData.FormBindingData = formBindingData.createFormBindingData(cardData)
      formProvider.updateForm(formId, bindingData).catch((err: Error) => {
        console.error(`Failed to update form: ${JSON.stringify(err)}`)
      })
    } catch (err) {
      console.error(`Failed to update form: ${JSON.stringify(err)}`)
    }
  }

  private readUserData(): UserData {
    try {
      const options: preferences.Options = { name: PREFERENCES_NAME }
      const store: preferences.Preferences = preferences.getPreferencesSync(this.context, options)
      const raw: preferences.ValueType = store.getSync(USER_DATA_KEY, '')
      if (typeof raw === 'string' && raw.length > 0) {
        return JSON.parse(raw) as UserData
      }
    } catch (err) {
      console.error(`Failed to read card data: ${JSON.stringify(err)}`)
    }
    return StorageService.createDefaultUserData()
  }
}
